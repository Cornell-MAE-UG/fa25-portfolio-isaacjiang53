---
layout: project
title: Autonomous Boat Position Control (PI & PID)
description: MAE 3260 Final Group Project
technologies: [MATLAB, PID Control, Pole Placement, Transfer Functions, Step & Disturbance Response, Bode / Phase Margin]
image: /assets/boat-pid-step.png
---

## Table of Contents
* [Overview](#overview)
* [Integral Control](#integral-control)
* [Closed-Loop Model](#closed-loop-model)
* [Pole Placement for the PID Controller](#pole-placement)
* [Simulated Results](#results)

---

<a name="overview"></a>
## Overview

For the MAE 3260 (System Dynamics) final group project, our team of four designed a controller to position an autonomous boat. We modeled the boat in one dimension as a mass with linear drag, driven by a thrust force and a constant current disturbance:

<p align="center">m ẍ + d ẋ = F + F<sub>dist</sub></p>

My part of the project was the **PI and PID controller design**: choosing the gains K<sub>p</sub>, K<sub>i</sub> and K<sub>d</sub>, then checking command following and disturbance rejection.

**Design requirements:**
* Maximum overshoot **< 10%**
* 5% settling time **< 15 s**
* Rise time **< 5 s**
* Phase margin **> 60°**
* Peak thrust **< 3617 N**
* Peak displacement from a disturbance **< 0.30 m**

---

<a name="integral-control"></a>
## Integral Control

The P and PD controllers position the boat quickly, but they overshoot and leave a steady-state error (about 0.4 m from the target in our model) when the current pushes on the boat. An integral term fixes this: it accumulates the error over time and keeps increasing the control input until the steady-state error reaches zero. The challenge is tuning K<sub>p</sub>, K<sub>i</sub> and K<sub>d</sub> so the integrator removes the error without breaking the overshoot, settling and rise time requirements.

---

<a name="closed-loop-model"></a>
## Closed-Loop Model

With the PID control law F = −(K<sub>p</sub> + K<sub>i</sub>/s + K<sub>d</sub>s)X, the closed-loop transfer functions from the disturbance and from the reference command are:

![Closed-loop transfer functions]({{ "/assets/boat-closed-loop-tf.png" | relative_url }}){: class="project-image" style="max-width: 500px; display: block; margin: 0 auto; float: none;"}

**Why PI alone was not enough:** I first tried a PI controller by setting K<sub>d</sub> = 0. Dividing the characteristic equation by m gives

<p align="center">s³ + (d/m)s² + (K<sub>p</sub>/m)s + K<sub>i</sub>/m = 0</p>

The sum of the closed-loop poles equals −d/m = −0.0806 s<sup>−1</sup>, no matter what K<sub>p</sub> and K<sub>i</sub> are. Without K<sub>d</sub>, the poles can only shift slightly to the left, so the PI design either exceeded the overshoot limit or missed the settling time (see the PI curves in Figure 1). Adding derivative control frees that sum, so **PID was the final design**.

---

<a name="pole-placement"></a>
## Pole Placement for the PID Controller

I used pole placement to choose gains that meet the specifications. The target poles were a pair of complex poles, with the damping ratio ζ set by the overshoot limit and the natural frequency ω<sub>n</sub> set by the rise and settling time limits, plus one slow real pole at s = −a for the integrator.

![Requirement calculations for zeta and omega_n]({{ "/assets/boat-pole-requirements.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}

| Requirement | Constraint |
| :--- | :--- |
| Overshoot < 10% | ζ ≥ 0.59 |
| Settling time < 15 s | ω<sub>n</sub> > 0.28 rad/s |
| Rise time < 5 s | ω<sub>n</sub> > 0.36 rad/s |
| **Chosen** | **ζ = 0.72, ω<sub>n</sub> = 0.55 rad/s** |

Matching the coefficients of the desired polynomial (s² + 2ζω<sub>n</sub>s + ω<sub>n</sub>²)(s + a) to the closed-loop characteristic equation gives the gain equations:

<p align="center">K<sub>d</sub> = m(a + 2ζω<sub>n</sub>) − d, &nbsp;&nbsp; K<sub>p</sub> = m(ω<sub>n</sub>² + 2ζω<sub>n</sub>a), &nbsp;&nbsp; K<sub>i</sub> = m a ω<sub>n</sub>²</p>

With ζ = 0.72, ω<sub>n</sub> = 0.55 rad/s and a = K<sub>i</sub>/K<sub>p</sub> ≈ 0.0227 s<sup>−1</sup>:

<p align="center"><b>K<sub>p</sub> ≈ 700, &nbsp; K<sub>i</sub> ≈ 15, &nbsp; K<sub>d</sub> ≈ 1600</b></p>

---

<a name="results"></a>
## Simulated Results

I simulated the PID controller in MATLAB with the gains from pole placement and checked it against every requirement. All of them were met:

| | Requirement | Simulated Result | Pass/Fail |
| :--- | :--- | :--- | :--- |
| Max overshoot | < 10% | 9.3% | ✓ Pass |
| 5% settling time | < 15 s | 13.3 s | ✓ Pass |
| Phase margin | > 60° | 67.2° | ✓ Pass |
| Peak thrust | < 3617 N | 3500 N | ✓ Pass |
| Disturbance peak | < 0.30 m | 0.283 m at 7 s | ✓ Pass |

After the disturbance, the boat returns to within 5 cm of its target in 82 s.

![Comparison of controllers for a 5 m step]({{ "/assets/boat-controller-comparison.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 1. Position response to a 5 m step command for the P, PD, PI (damped and stiff) and PID (Design A) controllers, linear model.</i></p>

![PID step response]({{ "/assets/boat-pid-step.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 2. PID response to a 5 m step command. Dashed lines mark the 5 m target and the ±5% band. Overshoot peaks at 9.3% and the response settles in 13.3 s.</i></p>

Compared with the other controllers in Figure 1, the P controller oscillates heavily, the PI controllers are either too slow or too oscillatory (because the pole sum is fixed), and the PID design reaches the target quickly with small overshoot and no steady-state error.

[PDF of report:]({{ "/assets/MAE-3260-Autonomous-Boat-PID-Report.pdf" | relative_url }})
