# CrowPanel 5.0" HMI Enclosure

3D-printed two-part enclosure for the Elecrow CrowPanel 5.0" HMI display module.

![Enclosure preview](preview.png)

## Bill of Materials

| Item | Qty | Spec |
|------|-----|------|
| M3 flat-head (CSK) screws | 4 | M3×5, 90° countersunk |
| M3 male-female hex standoffs | 4 | 5 mm AF body, 8 mm length, 6 mm male thread |
| M3 heat-set inserts | 4 | 4 mm OD × 4.5 mm depth |
| IKEA ALFTA picture hook | 1 | wall mount |

## Assembly

1. Press M3 heat-set inserts into the front boss tips (accessible from the back opening).
2. Drop a standoff into each hex capture boss on the back plate — female end down, male thread up.
3. Drive an M3×5 flat-head screw from the outer face into each standoff's female end.
4. Place the PCB onto the standoffs (male threads through the PCB corner holes).
5. Slide the back plate into the front plate cavity.
6. Drive a screw from the front through each front boss heat-set insert to clamp the PCB.

## Print Settings

- **Orientation:** front plate face-down, back plate outer face down — no supports needed
- **Layer height:** 0.15–0.2 mm recommended
- **Walls:** 3+ perimeters (printed walls are 1 mm; extra perimeters add rigidity)
- **Material:** PLA or PETG

Set `PRINT_MODE = true` in `enclosure.scad` to generate a flat print-ready layout.
Use `RENDER = "front"` or `"back"` to export each part separately.

## Wall Mount

The back plate has a vertical keyhole slot sized for the IKEA ALFTA picture hook.
Hook mounts to wall → panel slides down until the hook shaft seats in the retention track.
