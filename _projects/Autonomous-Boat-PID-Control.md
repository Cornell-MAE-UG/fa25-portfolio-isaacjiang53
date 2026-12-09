---
layout: project
title: Autonomous Boat Position Control (PI & PID)
description: MAE 3260 Final Group Project
technologies: [MATLAB, PID Control, Pole Placement, Transfer Functions, State-Space Modeling, Block Diagrams, Bode Plots]
image: /assets/boat-pid-step.png
---

## Table of Contents
* [Overview](#overview)
* [Open-Loop Model](#open-loop-model)
* [State Space, P and PD Control](#p-pd-control)
* [Block Diagrams](#block-diagrams)
* [My Section: Integral Control](#integral-control)
* [My Section: Closed-Loop Model](#closed-loop-model)
* [My Section: Pole Placement for the PID Controller](#pole-placement)
* [My Section: Simulated Results](#results)
* [MATLAB Simulation](#matlab-sim)

---

<a name="overview"></a>
## Overview

For the MAE 3260 (System Dynamics) final group project, **"Oh (B)Rudder: Simulating the control system for an autonomous boat"**, our team of four simulated the control system of a GARC unmanned surface vessel. We modeled both the surge (forward) and yaw (heading) motion so the vessel could recover from disturbances, capped the rudder angle at 30° and the thrust at 3.6 kN to match the real GARC, and compared P, PD and PID control. Overall, the project cut the surge overshoot from 76.7% (P control) to under 10% (PID).

| Team member | Role |
| :--- | :--- |
| Laya Gopalakrishnan | Surge and yaw transfer functions, poles, open-loop response |
| Chris Guillen | State-space model, MATLAB simulation, P and PD control |
| **Isaac Jiang (me)** | **PI and PID controller design, pole placement, comparison with P/PD** |
| Andy Chen | Block diagrams for P, PI, PD and PID control, compass filter |

My part of the project was the **PI and PID controller design**: choosing the gains K<sub>p</sub>, K<sub>i</sub> and K<sub>d</sub>, then checking command following and disturbance rejection. The sections marked "My Section" are my work; the others summarize my teammates' sections that my design builds on.

---

<a name="open-loop-model"></a>
## Open-Loop Model

*Section by Laya Gopalakrishnan*

The only published GARC specifications are its mass, hull size, engine power and top speed. The remaining parameters come from two assumptions at top speed: power equals thrust times speed, and thrust equals drag because the boat can no longer accelerate:

<p align="center">F<sub>max</sub> = ηP / v<sub>max</sub> = (0.5 × 149,000 W) / 20.6 m/s = 3617 N, &nbsp;&nbsp; d = F<sub>max</sub> / v<sub>max</sub> = 175.6 N·s/m</p>

Applying Newton's second law along the surge axis and about the yaw axis gives two linear ODEs:

![Free body diagrams]({{ "/assets/boat-free-body-diagram.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 1. Free body diagrams for the boat: side view (surge) and top view (yaw).</i></p>

<p align="center">Surge: m ẍ + d ẋ = F + F<sub>dist</sub> &nbsp;&nbsp;&nbsp; Yaw: I θ̈ + N<sub>r</sub> θ̇ = F<sub>ψ</sub> L<sub>r</sub></p>

Dividing the yaw equation by N<sub>r</sub> gives the Nomoto model: when the rudder turns, the boat eases into a steady turn rate instead of turning instantly. The resulting transfer functions are

<p align="center">G<sub>x</sub>(s) = X(s)/F(s) = 1 / (ms² + ds), &nbsp;&nbsp; G<sub>θ</sub>(s) = Θ(s)/Ψ(s) = K / (Ts² + s)</p>

| Transfer function | Poles | Zeros |
| :--- | :--- | :--- |
| X(s)/F(s) | 0, −0.0806 | None |
| Θ(s)/Ψ(s) | 0, 0.667 | None |

At full thrust from rest, the boat's speed follows v(t) = (F<sub>max</sub>/d)(1 − e<sup>−t/τ</sup>), reaching the published top speed of 20.6 m/s with a time constant τ = m/d = 12.4 s:

![Open-loop velocity step]({{ "/assets/boat-open-loop-velocity.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 2. Boat speed after full thrust is applied.</i></p>

![Bode plots]({{ "/assets/boat-bode-plots.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 3. Bode plots for the surge position and yaw transfer functions.</i></p>

Below the corner frequency ω<sub>c</sub>, the magnitude drops 20 dB per decade with a phase near −90°; above it, the magnitude drops 40 dB per decade and the phase falls to −180°. The 12.4 s surge time constant means the boat is heavy and the water damps it weakly, so any feedback controller will overshoot and oscillate unless it adds damping. The yaw plant responds faster than the surge plant.

---

<a name="p-pd-control"></a>
## State Space, P and PD Control

*Section by Chris Guillen*

The state vector holds both the boat's position and velocity, x<sub>1</sub> = x and x<sub>2</sub> = ẋ, since both matter for positioning and the form works well for the MATLAB simulation:

![State-space hand calculation]({{ "/assets/boat-state-space.png" | relative_url }}){: class="project-image" style="max-width: 600px; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 4. State-space matrix hand calculation.</i></p>

![P and PD transfer function derivation]({{ "/assets/boat-p-pd-transfer-functions.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 5. Derivation of the closed-loop transfer functions for P and PD control.</i></p>

With m = 2177 kg, d = 175 N·s/m and a 200 N disturbance, K<sub>p</sub> = 500 was chosen to keep the thrust below the 3.6 kN limit. Setting the PD damping ratio to ζ = 0.7 gives

<p align="center">K<sub>d</sub> = 2ζ√(mK<sub>p</sub>) − d = 2(0.7)√(2177 × 500) − 175 ≈ 1285 N·s/m, &nbsp;&nbsp; ω<sub>n</sub> = √(K<sub>p</sub>/m) = 0.479 rad/s</p>

P control alone has very little damping (ζ = 0.084), so it overshoots by 76.7% and takes 93 s to settle. Adding derivative control (ζ = 0.70) cuts the overshoot to 4.6% and the settling time to 12.5 s. The poles move left (faster decay) and closer to the real axis (less oscillation):

<div markdown="1">
  ![P and PD step responses]({{ "/assets/boat-p-pd-response.png" | relative_url }}){: class="inline-image-l" style="width: 55%;"}
  ![P vs PD poles]({{ "/assets/boat-p-pd-poles.png" | relative_url }}){: class="inline-image-r" style="width: 40%;"}
</div>
<div style="clear: both;"></div>
<p align="center"><i>Figure 6. Left: position response for P and PD control. Right: closed-loop poles for P vs PD.</i></p>

Even with PD, a steady-state error remains, because it depends only on the disturbance and K<sub>p</sub>:

<p align="center">e<sub>ss</sub> = F<sub>dist</sub> / K<sub>p</sub> = 200 / 500 = 0.4 m</p>

This is why integral control is needed, which is where my section starts.

---

<a name="block-diagrams"></a>
## Block Diagrams

*Section by Andy Chen*

The heading (yaw) system of the GARC is shown in block diagram form for the open loop and each closed-loop controller. In each one, the control input is the rudder angle ψ, which sets a yaw rate through the first-order Nomoto model G(s) = K/(τs + 1); integrating the yaw rate gives the heading θ.

![Open-loop block diagram]({{ "/assets/boat-block-open-loop.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 7. Open loop: the rudder command and the wind/current disturbance go straight into the plant. Nothing corrects for the disturbance.</i></p>

![PD block diagram]({{ "/assets/boat-block-pd.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 8. Closed loop with PD on the measurement. The derivative term reduces rudder deflection when the heading changes quickly, "braking" the boat so it doesn't overshoot.</i></p>

![PD with compass filter block diagram]({{ "/assets/boat-block-pd-compass.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 9. PD with a compass/GPS sensor. A low-pass filter F(s) = 1/(τ<sub>f</sub>s + 1) blocks high-frequency sensor noise and keeps the actual reading.</i></p>

![PI block diagram]({{ "/assets/boat-block-pi.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 10. Closed loop with PI on the error. K(s) = K<sub>p</sub> + K<sub>i</sub>/s accounts for both the current and the accumulated heading error.</i></p>

![PID block diagram]({{ "/assets/boat-block-pid.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 11. Closed loop with PID: integral on both paths, derivative on the measurement to avoid overshoot from the integrator.</i></p>

---

<a name="integral-control"></a>
## My Section: Integral Control

The P and PD controllers position the boat quickly, but they overshoot and leave a steady-state error (0.4 m) when the current pushes on the boat. An integral term fixes this: it accumulates the error over time and keeps increasing the control input until the steady-state error reaches zero. The challenge is tuning K<sub>p</sub>, K<sub>i</sub> and K<sub>d</sub> so the integrator removes the error without breaking the other requirements.

**Design requirements:**
* Maximum overshoot **< 10%**
* 5% settling time **< 15 s**
* Rise time **< 5 s**
* Phase margin **> 60°**
* Peak thrust **< 3617 N**
* Peak displacement from a disturbance **< 0.30 m**

---

<a name="closed-loop-model"></a>
## My Section: Closed-Loop Model

With the PID control law F = −(K<sub>p</sub> + K<sub>i</sub>/s + K<sub>d</sub>s)X, the closed-loop transfer functions from the disturbance and from the reference command are:

![Closed-loop transfer functions]({{ "/assets/boat-closed-loop-tf.png" | relative_url }}){: class="project-image" style="max-width: 500px; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 12. Closed-loop transfer functions with PID control.</i></p>

**Why PI alone was not enough:** I first tried a PI controller by setting K<sub>d</sub> = 0. Dividing the characteristic equation by m gives

<p align="center">s³ + (d/m)s² + (K<sub>p</sub>/m)s + K<sub>i</sub>/m = 0</p>

The sum of the closed-loop poles equals −d/m = −0.0806 s<sup>−1</sup>, no matter what K<sub>p</sub> and K<sub>i</sub> are. Without K<sub>d</sub>, the poles can only shift slightly to the left, so the PI design either exceeded the overshoot limit or missed the settling time (see the PI curves in Figure 14). Adding derivative control frees that sum, so **PID was the final design**.

---

<a name="pole-placement"></a>
## My Section: Pole Placement for the PID Controller

I used pole placement to choose gains that meet the specifications. The target poles were a pair of complex poles, with the damping ratio ζ set by the overshoot limit and the natural frequency ω<sub>n</sub> set by the rise and settling time limits, plus one slow real pole at s = −a for the integrator.

![Requirement calculations for zeta and omega_n]({{ "/assets/boat-pole-requirements.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 13. Converting the overshoot, settling time and rise time limits into ζ and ω<sub>n</sub>.</i></p>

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
## My Section: Simulated Results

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
<p align="center"><i>Figure 14. Position response to a 5 m step command for the P, PD, PI (damped and stiff) and PID (Design A) controllers, linear model.</i></p>

![PID step response]({{ "/assets/boat-pid-step.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 15. PID response to a 5 m step command. Dashed lines mark the 5 m target and the ±5% band. Overshoot peaks at 9.3% and the response settles in 13.3 s.</i></p>

Compared with the other controllers in Figure 14, the P controller oscillates heavily, the PI controllers are either too slow or too oscillatory (because the pole sum is fixed), and the PID design reaches the target quickly with small overshoot and no steady-state error.

---

<a name="matlab-sim"></a>
## MATLAB Simulation

Based on all of our physics models, we generated an interactive MATLAB simulation of the GARC's control system with Claude. It lets us change the P, I and D gains, disturbances, speed and rudder limits, and shows the boat's cross-track error, rudder angle and a top view of its path.

![MATLAB simulation]({{ "/assets/boat-matlab-sim.png" | relative_url }}){: class="project-image" style="max-width: 100%; display: block; margin: 0 auto; float: none;"}
<p align="center"><i>Figure 16. Physics-based MATLAB simulation (generated with Claude).</i></p>

[PDF of full group report]({{ "/assets/MAE-3260-Autonomous-Boat-PID-Report.pdf" | relative_url }})
