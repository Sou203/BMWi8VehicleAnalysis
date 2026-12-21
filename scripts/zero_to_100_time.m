function t = zero_to_100_time(p)
% Time from 0 to 100 km/h [s] for the inputs in the struct p.
%
% Same equations as sections 2, 4, 5 and 6 of bmw_i8_analysis.m, without the
% figures, so the run can be repeated with changed inputs (see sensitivity.m).

G = p.m * 9.81; % Weight force [N]
v_run = 0:0.1:100; % Speeds of the run [km/h]

% Resistance on a flat road [N], held at its 10 km/h value below 10 km/h
Gf = G * p.wd; % Front axle load [N]
Gr = G * (1 - p.wd); % Rear axle load [N]
Froll = p.fR * (1.3-0.3*p.pf/p.pTf) * (1.3-0.3*2*p.NTf/Gf) * Gf + ...
        p.fR * (1.3-0.3*p.pr/p.pTr) * (1.3-0.3*2*p.NTr/Gr) * Gr;
FR = @(v) p.rho/2 * p.cd * p.A * (v/3.6).^2 + ...
          interp1([0 p.vT], [Froll(1) Froll], v, 'pchip', NaN);

% Acceleration of each gear, limited by torque or by grip [m/s^2]
a = NaN(numel(p.i_g), numel(v_run));
for i = 1:numel(p.i_g)
  ratio = p.i_g(i) * p.i_f;
  v = 2*pi*p.Rd * (p.nm/60) / ratio * 3.6; % Speed in this gear [km/h]
  Fx = p.eta * p.Mm * ratio / p.Rd; % Force at the wheels [N]
  phi = 1.04 + p.k_rot * ratio^2; % Rotating mass factor
  ai = min((Fx - FR(v)) / (phi * p.m), (p.mu * G - FR(v)) / p.m);
  a(i,:) = interp1(v, ai, v_run, 'linear', NaN);
  if i == 1
    a(1, v_run < v(1)) = ai(1); % Simplified launch
  end
end

% Always the gear with the most acceleration, plus the time per gear change
[a_best, gear] = max(a, [], 1);
dt = (0.1/3.6) * (1./a_best(1:end-1) + 1./a_best(2:end)) / 2;
t = sum(dt) + sum(diff(gear) ~= 0) * p.t_shift;
end
