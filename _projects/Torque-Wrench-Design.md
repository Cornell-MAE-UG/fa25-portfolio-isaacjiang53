---
layout: project
title: Torque Wrench Design
description: MAE 3270 Final Design Project
technologies: [MATLAB, Fusion 360 CAD, ANSYS FEA, Materials Selection, Fracture & Fatigue Analysis]
image: /assets/images/torque-wrench/final-cad-dimensions.png
---

## Table of Contents
* [Overview](#overview)
* [Baseline Design](#baseline-design)
* [My Design](#my-design)
* [Reflection](#reflection)

---

<a name="overview"></a>
## Overview

For the final design project in MAE 3270 (Mechanics of Engineering Materials), I designed a non-ratcheting, 3/8 inch drive, horizontally indicating torque wrench rated for **600 in-lbf**. The wrench reads torque from the deflection of its handle relative to an unloaded indicator bar, so the design goal was to **maximize the load-point deflection** (at least 1 inch at the rated torque) without failing in any of these ways:

* **Static yield:** safety factor X<sub>o</sub> ≥ 2
* **Crack growth** from an assumed 0.04 in (1 mm) crack: safety factor X<sub>K</sub> ≥ 2
* **Fatigue** under fully reversed ±600 in-lbf for 10<sup>5</sup> cycles: safety factor X<sub>S</sub> ≥ 1.5

I also had to consider cost, weight, recyclability, machinability and corrosion resistance using the Granta materials database.

The workflow combined hand calculations in MATLAB (treating the handle as a cantilever beam), a CAD model in Fusion 360, and finite element analysis in ANSYS to check the design.

**Key relationship:** For a cantilever with bending stress σ, the load-point deflection is

<p align="center">δ = 2σL² / (3Eh)</p>

So to get the most deflection at an allowable stress, you want a material with a high allowable stress relative to its stiffness (E), a long lever arm L, and a thin in-plane width h. The thickness b then sets the stress level.

MATLAB script used for the hand calculations: [torque_wrench_hand_calc.m]({{ "/assets/torque_wrench_hand_calc.m" | relative_url }})

---

<a name="baseline-design"></a>
## Baseline Design

The baseline design was an M42 steel handle with L = 16 in, h = 0.45 in and b = 0.5 in.

<p align="center">
  <b>Hand Calculation Results (MATLAB)</b>
</p>

![Baseline hand calculation output]({{ "/assets/images/torque-wrench/baseline-hand-calc.png" | relative_url }}){: class="project-image" style="max-width: 600px; display: block; margin: 0 auto; float: none;"}

The baseline fails two requirements. Its deflection is only **0.421 in**, and its crack-growth safety factor is only **1.06**, because M42 steel has low fracture toughness.

<p align="center">
  <b>FEM Results (ANSYS)</b>
</p>

![Baseline FEM total deformation]({{ "/assets/images/torque-wrench/baseline-fem-deformation.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Total deformation of the baseline design under T = 600 in-lbf (F = 37.5 lbf at L = 16 in), with the drive clamped in its upper 0.4 in.</i></p>

![Baseline FEM normal stress]({{ "/assets/images/torque-wrench/baseline-fem-stress.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Normal stress along the handle axis (σ<sub>z</sub>) for the baseline design, with probe values near the drive.</i></p>

| | Hand Calculation | FEM | % Difference |
| :--- | :--- | :--- | :--- |
| Max normal stress (anywhere) | 35.56 ksi | 93.13 ksi (drive/handle corner) | 61.82% |
| Normal stress along handle | 35.56 ksi | 35.50 ksi | 0.16% |
| Load point deflection | 0.421 in | 0.467 in | 9.85% |

**Stress comparison:** The FEM peak of 93.13 ksi sits at the sharp 90° corner where the drive meets the handle, about 2.6× the hand-calculated value. Beam theory gives only the nominal stress M·c/I and ignores stress concentrations. A perfectly sharp re-entrant corner is also a singularity in FEM, so the peak value depends on the mesh. Away from the corner, the FEM stress along the handle (35.50 ksi) matches the hand calculation within 0.16%, and it decreases along the handle as the bending moment drops toward the load point.

**Deflection comparison:** The FEM deflection is about 10% higher than the hand calculation. The hand calculation assumes the handle is perfectly fixed at the drive. In the FEM, only the upper 0.4 in of the drive is clamped, so the rest of the drive twists under the torque, and the handle material around the drive deforms locally. Even a small rotation at the root is amplified by the 16 in lever arm, adding roughly 0.03 in at the load point.

---

<a name="my-design"></a>
## My Design

<p align="center">
  <b>Material Selection</b>
</p>

I chose **7075-T6 aluminum**. Aluminum is about 3× less stiff than steel, so it deflects about 3× more at the same stress. 7075-T6 also has much higher fracture toughness relative to its stiffness than M42, and it is cheap, recyclable and machinable.

| Property | Value |
| :--- | :--- |
| Young's modulus, E | 10.5 Msi |
| Poisson's ratio, ν | 0.33 |
| Yield strength | 71.8 ksi |
| Fracture toughness, K<sub>IC</sub> | 24.3 ksi√in |
| Fatigue strength (10<sup>5</sup> cycles, R = −1) | 33.5 ksi (midpoint of Granta S-N band; 30 ksi lower bound) |
| Density | 0.101 lb/in³ |
| Cost | $2.72/lb |

<p align="center">
  <b>Design Iteration</b>
</p>

I iterated the dimensions in MATLAB using these steps:

1. My first aluminum design (L = 20 in, h = 0.40 in, b = 1.0 in) met the deflection target but failed fatigue when checked against the Granta 10<sup>7</sup>-cycle strength.
2. Reading the 10<sup>5</sup>-cycle value from the Granta S-N curve and increasing b fixed fatigue.
3. I then increased the width h to 0.45 in. That gives the 3/8 in drive more material on each side of its base (0.038 in per side).
4. To recover the deflection lost to the wider handle, I lengthened the lever arm to L = 22 in.

Final dimensions: **L = 22 in** (drive center to load point), **h = 0.45 in** (in-plane width), **b = 1.0 in** (thickness).

![Final hand calculation output]({{ "/assets/images/torque-wrench/final-hand-calc.png" | relative_url }}){: class="project-image" style="max-width: 600px; display: block; margin: 0 auto; float: none;"}

| Requirement | Baseline | My Design | Required |
| :--- | :--- | :--- | :--- |
| Load point deflection | 0.421 in ✗ | **1.214 in** ✓ | ≥ 1 in |
| Max normal stress | 35.56 ksi | 17.78 ksi | — |
| Strength safety factor | 10.4 ✓ | 4.04 ✓ | ≥ 2 |
| Crack growth safety factor | 1.06 ✗ | **3.44** ✓ | ≥ 2 |
| Fatigue safety factor | 4.22 ✓ | 1.88 ✓ (1.69 at lower bound) | ≥ 1.5 |
| Weight | 1.04 lb | 1.00 lb | — |
| Material cost | $6.26 | $2.72 | — |

<p align="center">
  <b>CAD Model (Fusion 360)</b>
</p>

![Final CAD with dimensions]({{ "/assets/images/torque-wrench/final-cad-dimensions.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}

<div markdown="1">
  ![Handle cross section]({{ "/assets/images/torque-wrench/final-cad-bottom-view.png" | relative_url }}){: class="inline-image-l" style="width: 45%;"}
  ![Drive placement]({{ "/assets/images/torque-wrench/final-cad-back-view.png" | relative_url }}){: class="inline-image-r" style="width: 45%;"}
</div>
<div style="clear: both;"></div>
<p align="center"><i>Left: handle cross section (h = 0.45 in, b = 1.00 in). Right: 3/8 in square drive placement on the handle.</i></p>

<p align="center">
  <b>Loads and Boundary Conditions (ANSYS)</b>
</p>

![Loads and boundary conditions]({{ "/assets/images/torque-wrench/final-fem-loads-bcs.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}

* **A:** Fixed displacement (zero in all directions) on the upper 0.4 in of the drive.
* **B:** 27.273 lbf in the +X direction (in the plane of rotation, perpendicular to the handle) on the end face, 22 in from the drive. This gives T = 600 in-lbf.

<p align="center">
  <b>FEM Results</b>
</p>

![Final FEM normal stress]({{ "/assets/images/torque-wrench/final-fem-stress.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
![Final FEM normal stress probes]({{ "/assets/images/torque-wrench/final-fem-stress-1.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
![Final FEM normal stress near drive]({{ "/assets/images/torque-wrench/final-fem-stress-2.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Normal stress along the handle axis (σ<sub>z</sub>), with probe values near the drive.</i></p>

![Final FEM total deformation]({{ "/assets/images/torque-wrench/final-fem-deformation.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Total deformation of the final design under T = 600 in-lbf.</i></p>

| | Hand Calculation | FEM | % Difference |
| :--- | :--- | :--- | :--- |
| Max normal stress (anywhere) | 17.78 ksi | 73.27 ksi (drive/handle corner) | 75.73% |
| Normal stress along handle | 17.78 ksi | 17.11 ksi | 3.95% |
| Load point deflection | 1.214 in | 1.432 in | 15.23% |

**Stress:** The FEM peak (73.27 ksi tension, with −63.41 ksi compression on the opposite side) is again at the sharp corners where the drive meets the handle. Because it is a singularity, the value depends on the mesh and is not a physical stress. A manufactured part would have a fillet at this junction, which would lower the peak to a finite value, and adding that fillet would be the next design iteration. Just outside the junction, the FEM stress of 17.11 ksi matches the hand calculation within 3.95%. Further along the handle, the stress decreases as the moment drops.

**Deflection:** The FEM deflection is 15% higher than the hand calculation. The difference is larger than for the baseline because aluminum's shear modulus is about ⅓ of steel's, so the aluminum drive twists more. That root rotation, amplified by the 22 in lever arm, adds an estimated 0.12 in at the load point. Both results exceed the 1 in requirement. The FEM sensitivity is about **0.0024 in per in-lbf**, roughly 3× the baseline.

<p align="center">
  <b>Weight, Cost and Sustainability</b>
</p>

* **Weight:** 1.00 lb
* **Material cost:** $2.72
* **Recyclable:** Yes
* **Fresh-water corrosion resistance:** Excellent
* **Machinability:** Acceptable

**Note:** The 3/8 in square drive carries the full torque in torsion (about 55 ksi nominal), which aluminum cannot sustain. A production wrench would use a hardened steel drive insert pressed or pinned into the aluminum head.

---

<a name="reflection"></a>
## Reflection

**What other environmental, economic, safety or aesthetic factors would you consider?**
For a real product, I would add an overload limit, a fillet at the drive junction and a hardened steel drive insert for safety, and make sure the scale reads accurately enough to tighten fasteners correctly. I would also account for the chemicals used in aluminum production and anodizing, as well as how comfortable the grip is and how readable the scale is for the user.

**What additional information, knowledge and skills would you need?**
I would need to learn manufacturing processes and how to estimate their costs, GD&T and tolerance analysis, and the industry standards for torque tools. I would also need experience with calibration, physical prototype and fatigue testing, and the supply chain and liability side of selling a product.

**How would you acquire that knowledge beyond Google and AI?**
I would use primary sources such as published standards, engineering handbooks and supplier datasheets. I would also learn from machinists, senior engineers and supplier application engineers, and from taking apart competitors' wrenches and testing my own prototypes, since physical testing shows what analysis misses.

**Why is lifelong learning essential for engineers?**
This project showed me that a design that passes every hand calculation can still hide problems, like the stress concentration and drive twist my FEM revealed. Tools, materials and standards will also keep changing throughout my career. I plan to keep learning through mentors and design reviews, professional development and hands-on manufacturing experience.

[PDF of assignment:]({{ "/assets/MAE-3270-Torque-Wrench-Portfolio.pdf" | relative_url }})
