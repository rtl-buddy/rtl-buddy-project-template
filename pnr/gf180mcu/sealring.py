# Seal ring for the gf180mcu platforms, run by `rb pnr` on the streamed GDS
# when a run sets `seal-ring: true`.
#
# Referenced by `seal-ring.script` of both gf180mcu entries in
# ../../root_config.yaml. rb runs it as
#   klayout -b -r sealring.py -rd input=<gds> -rd output=<gds> \
#     -rd die_width=<um> -rd die_height=<um>
# It draws the PDK's seal ring PCell (libs.tech/klayout/tech/pymacros) at the
# die size and places it at the origin of the top cell, as the PDK's own
# libs.tech/klayout/tech/scripts/sealring.py does; that script takes its
# arguments through click, which KLayout's Python does not have.

import os
import sys

import pya

_PDK = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..",
    "..",
    "pdk",
    "gf180mcu",
    "gf180mcuD",
)
sys.path.insert(1, os.path.join(_PDK, "libs.tech", "klayout", "tech", "pymacros"))

from sealring_cells import gf180mcu_sealring  # noqa: E402

gf180mcu_sealring()

layout = pya.Layout()
layout.read(input)  # noqa: F821 - set by klayout -rd
top = layout.top_cell()

pcell = layout.create_cell(
    "sealring",
    "gf180mcu_sealring",
    {"w": float(die_width), "h": float(die_height)},  # noqa: F821
)
static = layout.convert_cell_to_static(pcell.cell_index())
layout.delete_cell(pcell.cell_index())
layout.rename_cell(static, "sealring")
top.insert(pya.CellInstArray(static, pya.Trans(0, 0)))

options = pya.SaveLayoutOptions()
options.write_context_info = False
layout.write(output, options)  # noqa: F821
