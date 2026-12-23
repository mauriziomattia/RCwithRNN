function [Lhs, Rhs, RelErr] = lorenzEquationCheck(t, X, Par)
%
%  [Lhs, Rhs, RelErr] = lorenzEquationCheck(t, X[, Par])
%
%  Checks how well the time courses X = (x, y, z) (3 x numel(t), e.g. the
%  readouts of a digital twin) satisfy the equations of the Lorenz system:
%  left-hand sides Lhs = dX/dt (centered finite differences, MATLAB
%  gradient) and right-hand sides
%     Rhs = [sigma (y - x); x (rho - z) - y; x y - beta z].
%  RelErr: relative error per equation, |Lhs - Rhs|/|Lhs| (2-norms over
%  time). Par: as in simulateLorenz (defaults sigma = 10, rho = 28,
%  beta = 8/3).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

if nargin < 3, Par = struct(); end
if ~isfield(Par,'sigma'), Par.sigma = 10; end
if ~isfield(Par,'rho'), Par.rho = 28; end
if ~isfield(Par,'beta'), Par.beta = 8/3; end

Lhs = zeros(size(X));
for k = 1:3
   Lhs(k,:) = gradient(X(k,:), t);
end
x = X(1,:);  y = X(2,:);  z = X(3,:);
Rhs = [Par.sigma*(y - x); x.*(Par.rho - z) - y; x.*y - Par.beta*z];
RelErr = vecnorm(Lhs - Rhs, 2, 2)./vecnorm(Lhs, 2, 2);

end % [Lhs, Rhs, RelErr] = lorenzEquationCheck(...)
