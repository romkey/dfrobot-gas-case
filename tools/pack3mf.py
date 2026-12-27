#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 John Romkey <romkey@users.noreply.github.com>
# SPDX-License-Identifier: MIT
"""Pack STLs of one part into a 3MF, one STL per filament.

    pack3mf.py -o cover.3mf --name cover --layout runs body.stl accent.stl
    pack3mf.py -o leg.3mf --name leg --copies 4 leg.stl

The first STL is assigned to filament 1, the second to filament 2 and so on.
They must share one coordinate system; they become parts of a single object, so
they stay registered to each other in the slicer.

3MF's own material tags are not enough for that. Slicers keep the assignments
in side files of their own, and they disagree about what a part is:

    --layout runs        one mesh; a part is a run of its triangles
    --layout components  one mesh per part, grouped by a parent object

Each kind of slicer loses the colours when given the other layout, so build
both. With one STL there is nothing to disagree about and the result opens
anywhere.

No printer, filament or print settings are included, so whatever the user has
selected is left alone.

Needs nothing outside the Python standard library.
"""

import argparse
import math
import re
import struct
import sys
import zipfile
from collections import Counter
from xml.sax.saxutils import escape, quoteattr

CORE = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"
XML = '<?xml version="1.0" encoding="UTF-8"?>\n'
IDENTITY = "1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"
PART_NAMES = ("body", "accent")
COLORS = ("#B8C4CC", "#E2583E", "#F2C14E", "#3B8EA5")

CONTENT_TYPES = XML + """\
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
 <Default Extension="config" ContentType="text/xml"/>
</Types>
"""
RELS = XML + """\
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
"""


def read_stl(path):
    """Return (vertices, triangles) with coincident vertices merged."""
    with open(path, "rb") as f:
        data = f.read()
    count = struct.unpack_from("<I", data, 80)[0] if len(data) >= 84 else -1
    if len(data) == 84 + 50 * count:
        points = [struct.unpack_from("<3f", data, 84 + 50 * t + 12 + 12 * k)
                  for t in range(count) for k in range(3)]
    else:
        points = [tuple(map(float, m)) for m in
                  re.findall(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", data)]

    index, triangles = {}, []
    for i in range(0, len(points), 3):
        t = tuple(index.setdefault(tuple(round(c, 5) + 0.0 for c in p), len(index))
                  for p in points[i:i + 3])
        if len(set(t)) == 3:
            triangles.append(t)
    return list(index), triangles


def check(path, triangles):
    """A part that is empty or not watertight would only fail later, on the bed."""
    if not triangles:
        sys.exit(f"{path}: no geometry")
    edges = Counter(e for a, b, c in triangles for e in ((a, b), (b, c), (c, a)))
    if any(n != 1 or edges.get((b, a)) != 1 for (a, b), n in edges.items()):
        sys.exit(f"{path}: mesh is not watertight")


def mesh_object(oid, name, mats, pindex, shift, vertices, triangles):
    yield (f'  <object id="{oid}" type="model" name={quoteattr(name)}'
           f' pid="{mats}" pindex="{pindex}">\n   <mesh>\n    <vertices>\n')
    for x, y, z in vertices:
        yield ('     <vertex x="%.7g" y="%.7g" z="%.7g"/>\n'
               % (x + shift[0], y + shift[1], z))
    yield "    </vertices>\n    <triangles>\n"
    for t in triangles:
        yield '     <triangle v1="%d" v2="%d" v3="%d"/>\n' % t
    yield "    </triangles>\n   </mesh>\n  </object>\n"


def model_xml(name, names, meshes, components, copies, spacing):
    """The 3MF model itself. Returns (xml, [(object id, [part ids]), ...]).

    Every copy is an object in its own right, meshes and all. Repeating one
    object in the build section would be smaller, but slicers then keep the
    filament assignments of the first copy only. Its position is in the vertices
    for a similar reason: a transform on the build item can end up applied to
    the first part of an object and not the rest.
    """
    n = len(meshes)
    if components:
        objects = [(c * (n + 1) + n + 1, [c * (n + 1) + i + 1 for i in range(n)])
                   for c in range(copies)]
    else:
        objects = [(c + 1, [c + 1]) for c in range(copies)]
    mats = objects[-1][0] + 1

    out = [XML, f'<model unit="millimeter" xml:lang="en-US" xmlns="{CORE}">\n',
           f' <metadata name="Title">{escape(name)}</metadata>\n',
           ' <metadata name="Application">dfrobot-gas-case</metadata>\n',
           f' <resources>\n  <basematerials id="{mats}">\n']
    out += [f'   <base name={quoteattr(part)} displaycolor="{COLORS[i % len(COLORS)]}"/>\n'
            for i, part in enumerate(names)]
    out.append("  </basematerials>\n")

    # Vertices are not shared between parts, so each stays a closed shell even
    # when they are strung together into one mesh.
    vertices, triangles = [], []
    for v, t in meshes:
        base = len(vertices)
        vertices += v
        triangles += [tuple(i + base for i in tri) for tri in t]

    # Copies go in a roughly square block; slicers recentre it on the bed.
    dx, dy = (max(v[k] for v in vertices) - min(v[k] for v in vertices) + spacing
              for k in range(2))
    cols = math.ceil(math.sqrt(copies))

    for c, (top, parts) in enumerate(objects):
        shift = c % cols * dx, c // cols * dy
        if components:
            for i, mesh in enumerate(meshes):
                out += mesh_object(parts[i], names[i], mats, i, shift, *mesh)
            out.append(f'  <object id="{top}" type="model" name={quoteattr(name)}>\n   <components>\n')
            out += [f'    <component objectid="{part}"/>\n' for part in parts]
            out.append("   </components>\n  </object>\n")
        else:
            out += mesh_object(top, name, mats, 0, shift, vertices, triangles)
    out.append(" </resources>\n <build>\n")
    out += [f'  <item objectid="{top}"/>\n' for top, _ in objects]
    out.append(" </build>\n</model>\n")
    return "".join(out), objects


def runs_config(objects, name, names, meshes):
    out = [XML, "<config>\n"]
    for top, _ in objects:
        out.append(f' <object id="{top}" instances_count="1">\n'
                   f'  <metadata type="object" key="name" value={quoteattr(name)}/>\n')
        first = 0
        for i, (_, triangles) in enumerate(meshes):
            last = first + len(triangles) - 1
            out.append(f'  <volume firstid="{first}" lastid="{last}">\n'
                       f'   <metadata type="volume" key="name" value={quoteattr(names[i])}/>\n'
                       '   <metadata type="volume" key="volume_type" value="ModelPart"/>\n'
                       f'   <metadata type="volume" key="matrix" value="{IDENTITY}"/>\n'
                       f'   <metadata type="volume" key="extruder" value="{i + 1}"/>\n'
                       "  </volume>\n")
            first = last + 1
        out.append(" </object>\n")
    out.append("</config>\n")
    return "".join(out)


def components_config(objects, name, names):
    out = [XML, "<config>\n"]
    for top, parts in objects:
        out.append(f'  <object id="{top}">\n'
                   f'    <metadata key="name" value={quoteattr(name)}/>\n'
                   '    <metadata key="extruder" value="1"/>\n')
        for i, part in enumerate(parts):
            out.append(f'    <part id="{part}" subtype="normal_part">\n'
                       f'      <metadata key="name" value={quoteattr(names[i])}/>\n'
                       f'      <metadata key="matrix" value="{IDENTITY}"/>\n'
                       f'      <metadata key="extruder" value="{i + 1}"/>\n'
                       "    </part>\n")
        out.append("  </object>\n")
    out.append("</config>\n")
    return "".join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("-o", "--output", required=True)
    ap.add_argument("--name", required=True, help="object name shown in the slicer")
    ap.add_argument("--layout", choices=("runs", "components"),
                    help="how parts are stored; required with more than one STL")
    ap.add_argument("--copies", type=int, default=1)
    ap.add_argument("--spacing", type=float, default=8, help="gap between copies, mm")
    ap.add_argument("stl", nargs="+")
    args = ap.parse_args()

    single = len(args.stl) == 1
    if not single and not args.layout:
        ap.error("--layout is required with more than one STL")

    meshes = []
    for path in args.stl:
        vertices, triangles = read_stl(path)
        check(path, triangles)
        meshes.append((vertices, triangles))

    names = [args.name] if single else [
        f"{args.name} {PART_NAMES[i] if i < len(PART_NAMES) else i + 1}"
        for i in range(len(meshes))]
    components = args.layout == "components" and not single
    model, objects = model_xml(args.name, names, meshes, components,
                               args.copies, args.spacing)

    files = {"[Content_Types].xml": CONTENT_TYPES,
             "_rels/.rels": RELS,
             "3D/3dmodel.model": model}
    if not components:
        files["Metadata/Slic3r_PE_model.config"] = runs_config(
            objects, args.name, names, meshes)
    if components or single:
        files["Metadata/model_settings.config"] = components_config(
            objects, args.name, names)

    with zipfile.ZipFile(args.output, "w") as z:
        for name, text in files.items():
            # Fixed timestamp, so an unchanged part packs to an identical file.
            info = zipfile.ZipInfo(name, (1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            z.writestr(info, text)


if __name__ == "__main__":
    main()
