function h = plotSweepPanel(Ax, x, Y, Color, LineStyle)
%
%  h = plotSweepPanel(Ax, x, Y, Color[, LineStyle])
%
%  Median (line with dots) and interquartile range (shaded band) across
%  replicas of a quantity Y (replicas x numel(x)) vs the swept parameter
%  x, on the axes Ax (logarithmic y). Non-finite values are treated as
%  missing (e.g. unmatched poles).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

if nargin < 5, LineStyle = '-'; end
Y(~isfinite(Y)) = NaN;
Q = prctile(Y, [25 50 75], 1);
ok = all(isfinite(Q), 1);
xs = x(ok);
fill(Ax, [xs fliplr(xs)], [Q(1,ok) fliplr(Q(3,ok))], Color, ...
   'FaceAlpha', 0.2, 'EdgeColor', 'none');
h = plot(Ax, xs, Q(2,ok), LineStyle, 'Color', Color, 'Marker', '.', 'MarkerSize', 6);
set(Ax, 'YScale', 'log')

end % h = plotSweepPanel(...)
