function [t, X] = simulateLorenz(t, X0, Par)
%
%  [t, X] = simulateLorenz(t, X0[, Par])
%
%  Integrates the Lorenz system (Lorenz, J Atmos Sci 1963),
%
%     dx/dt = sigma (y - x),
%     dy/dt = x (rho - z) - y,
%     dz/dt = x y - beta z,
%
%  with ode45 at tight tolerances (RelTol 1e-10, AbsTol 1e-12), sampled
%  on the time grid t (row vector). X0: initial state (3 x 1).
%  Par fields (defaults, the classical chaotic regime): sigma (10),
%  rho (28), beta (8/3).
%  X: 3 x numel(t) states (rows x, y, z).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

if nargin < 3, Par = struct(); end
if ~isfield(Par,'sigma'), Par.sigma = 10; end
if ~isfield(Par,'rho'), Par.rho = 28; end
if ~isfield(Par,'beta'), Par.beta = 8/3; end

f = @(t, X) lorenzField(X, Par);
opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-12);
[t, X] = ode45(f, t, X0(:), opts);
t = t';
X = X';

end % [t, X] = simulateLorenz(...)


function dX = lorenzField(X, Par)
dX = [Par.sigma*(X(2) - X(1)); X(1)*(Par.rho - X(3)) - X(2); X(1)*X(2) - Par.beta*X(3)];
end
