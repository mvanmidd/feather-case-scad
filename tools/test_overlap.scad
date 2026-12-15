// Sanity check: case and lid (assembled) must not intersect.
// openscad -D 'part="none"' -o /tmp/overlap.stl tools/test_overlap.scad
// -> resulting mesh should have ~zero volume.
include <../feather_case.scad>
intersection() { case_print(); lid_assembled(); }
