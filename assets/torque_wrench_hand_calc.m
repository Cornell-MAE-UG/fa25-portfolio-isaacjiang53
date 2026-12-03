%% MAE 3270 Final Design Project - Torque Wrench Hand Calculations
% Models the wrench handle as a cantilever beam clamped at the drive,
% with a lateral load F = M/L applied at distance L from the drive.
% Inputs below are the final design. Swap in the baseline values listed
% under INPUTS to reproduce the handout's baseline results.

clear; clc;

%% ---------------- INPUTS (final design: 7075-T6 Aluminum) ----------------
% Baseline check: M42 Steel, L=16, h=0.45, b=0.5, E=32e6, su=370e3,
%                 KIC=15e3, sfat=150e3, rho=0.29, cost=6
% Material values from Granta (midpoints); sfat read from the S-N curve at
% 1e5 cycles, R = -1 (band ~30-37 ksi; 30 ksi lower bound still passes).
name  = '7075-T6 Aluminum';
M     = 600;          % rated torque (in-lbf)
L     = 22;           % drive to load point (in)
h     = 0.45;         % width  -> in-plane bending depth (in)
b     = 1.0;          % thickness (in)
E     = 10.5E6;       % Young's modulus (psi)
nu    = 0.33;         % Poisson's ratio
su    = 71.8E3;       % yield strength - ductile material (psi)
KIC   = 24.3E3;       % fracture toughness (psi*sqrt(in))
sfat  = 33.5E3;       % fatigue strength, 1e5 cycles, R = -1 (psi)
rho   = 0.101;        % density (lb/in^3)
cost  = 2.72;         % $/lb
recyclable             = 'yes';
fresh_water_resistance = 'Excellent';
machinability          = 'Acceptable';

%% ---------------- REQUIREMENTS ----------------
a        = 0.04;   % assumed crack depth (in)
Y        = 1.12;   % edge-crack geometry factor (surface crack in bending)
delta_req = 1.0;   % min load-point deflection (in)
Xo_req   = 2;      % static strength
XK_req   = 2;      % crack growth
XS_req   = 1.5;    % fatigue

%% ---------------- ANALYSIS ----------------
F     = M/L;                        % lateral force at load point (lbf)
I     = b*h^3/12;                   % 2nd moment of area about bending axis (in^4)
c     = h/2;                        % distance to outer fiber (in)
sigma = M*c/I;                      % max bending stress, at the drive (psi)
delta = F*L^3/(3*E*I);              % cantilever tip deflection (in)

Xo = su/sigma;                      % static safety factor
K  = Y*sigma*sqrt(pi*a);            % stress intensity factor
XK = KIC/K;                         % crack-growth safety factor
XS = sfat/sigma;                    % fatigue safety factor (fully reversed)

V      = b*h*L;                     % handle volume (in^3) - prismatic bar
weight = rho*V;                     % lb
mcost  = weight*cost;               % $

%% ---------------- OUTPUT ----------------
fprintf('Design: %s  (L = %.2f in, h = %.3f in, b = %.3f in)\n\n', name, L, h, b);
fprintf('Stress and deflection analysis\n');
fprintf('  load point deflection = %.3f in  %s\n', delta, passfail(delta >= delta_req));
fprintf('  max normal stress     = %.2f ksi\n\n', sigma/1e3);
fprintf('Safety factor results\n');
fprintf('  strength     = %.2f  %s\n', Xo, passfail(Xo >= Xo_req));
fprintf('  crack growth = %.2f  %s\n', XK, passfail(XK >= XK_req));
fprintf('  fatigue      = %.2f  %s\n\n', XS, passfail(XS >= XS_req));
fprintf('Environmental and economic factors\n');
fprintf('  weight = %.2f lb,  material cost = $%.2f\n', weight, mcost);
fprintf('  recyclable: %s | fresh water: %s | machinability: %s\n', ...
        recyclable, fresh_water_resistance, machinability);

%% ---------------- DESIGN SWEEP ----------------
% Scans h and b for the current material and L, keeps designs that meet all
% four hard requirements, and lists the 15 with the most deflection.
hs = 0.25:0.01:0.60;  bs = 0.40:0.05:1.50;
results = [];
for hh = hs
  for bb = bs
    Ii = bb*hh^3/12;  s = M*(hh/2)/Ii;  d = (M/L)*L^3/(3*E*Ii);
    xo = su/s;  xk = KIC/(Y*s*sqrt(pi*a));  xs = sfat/s;
    if d >= delta_req && xo >= Xo_req && xk >= XK_req && xs >= XS_req
      results(end+1,:) = [hh bb d s/1e3 xo xk xs rho*bb*hh*L]; %#ok<SAGROW>
    end
  end
end
fprintf('\nPassing designs for %s, L = %.1f in (top 15 by deflection):\n', name, L);
if isempty(results)
  disp('  None - try a longer L or a different material.');
else
  results = sortrows(results,-3);
  T = array2table(results(1:min(15,end),:), 'VariableNames', ...
      {'h_in','b_in','defl_in','sigma_ksi','Xo','XK','XS','weight_lb'});
  disp(T);
end

%% ---------------- helper ----------------
function str = passfail(ok)
    if ok, str = 'PASS'; else, str = 'FAIL'; end
end
