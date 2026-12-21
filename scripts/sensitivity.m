% =========================================================================
% BMW i8 - HOW MUCH THE 0 TO 100 KM/H TIME DEPENDS ON THE ASSUMPTIONS
% =========================================================================
% Changes one assumed or estimated input at a time and repeats the 0 to
% 100 km/h run. Run it from any folder: run('scripts/sensitivity.m')
% =========================================================================

clear all
script_dir = fileparts(mfilename('fullpath'));
if isempty(script_dir)
  script_dir = pwd;
end
addpath(script_dir)
run(fullfile(script_dir, 'VehicleData.m'))

names = {'m','wd','nm','Mm','i_g','i_f','eta','cd','A','rho','Rd','vT','fR', ...
         'pf','pTf','NTf','pr','pTr','NTr','mu','t_shift'};
base = struct();
for k = 1:numel(names)
  base.(names{k}) = eval(names{k});
end
base.k_rot = 0.0025; % Gear term of the rotating mass factor

t0 = zero_to_100_time(base);
fprintf('0 to 100 km/h with the original inputs: %.2f s\n\n', t0);

% Label, field, low value, high value
cases = {
  'Rotating mass, gear term',       'k_rot',   0.0015, 0.0035
  'Time per gear change [s]',       't_shift', 0.1,    0.3
  'Drivetrain efficiency',          'eta',     0.88,   0.95
  'Vehicle mass [kg]',              'm',       1535,   1610
  'Dynamic rolling radius [m]',     'Rd',      0.325,  0.341
  'Tyre-road friction coefficient', 'mu',      0.9,    1.1
  'Rolling resistance curve',       'fR',      fR,     1.5*fR
};
fprintf('%-32s %8s %8s %9s %9s\n', 'Input', 'low', 'high', 'time low', 'time high');
for k = 1:size(cases,1)
  lo = base;  lo.(cases{k,2}) = cases{k,3};
  hi = base;  hi.(cases{k,2}) = cases{k,4};
  if numel(cases{k,3}) > 1
    s = {'x 1', 'x 1.5'}; % A whole curve, scaled
  else
    s = {num2str(cases{k,3}), num2str(cases{k,4})};
  end
  fprintf('%-32s %8s %8s %+8.2f s %+8.2f s\n', cases{k,1}, s{1}, s{2}, ...
    zero_to_100_time(lo) - t0, zero_to_100_time(hi) - t0);
end
