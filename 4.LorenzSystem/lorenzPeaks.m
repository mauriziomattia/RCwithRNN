function [zPk, tPk] = lorenzPeaks(t, z)
%
%  [zPk, tPk] = lorenzPeaks(t, z)
%
%  Local maxima z_k of the sampled time course z(t), refined by parabolic
%  interpolation of the three samples around each maximum. Successive
%  maxima give the "tent" map (z_k, z_{k+1}) of the Lorenz system
%  (Lorenz, J Atmos Sci 1963).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

z = z(:)';  t = t(:)';
i = find(z(2:end-1) > z(1:end-2) & z(2:end-1) >= z(3:end)) + 1;
zm = z(i-1);  z0 = z(i);  zp = z(i+1);
den = zm - 2*z0 + zp;
d = 0.5*(zm - zp)./den;                     % Offset of the vertex (samples).
zPk = z0 - 0.25*(zm - zp).*d;
tPk = t(i) + d*(t(2) - t(1));

end % [zPk, tPk] = lorenzPeaks(...)
