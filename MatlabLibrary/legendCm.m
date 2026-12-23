function lgd = legendCm(Ax, h, Labels, Location)
%
%  lgd = legendCm(Ax, h, Labels[, Location])
%
%  Legend of the objects h with the given Labels in the axes Ax, with the
%  style of figureStyle (6 pt, no box, short line tokens). Location
%  (default 'north') must be inside the axes, so that the axes box is not
%  resized; the legend is horizontal for 'north' and 'south'.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

if nargin < 4 || isempty(Location)
   Location = 'north';
end
S = figureStyle();
Pos = Ax.Position;
lgd = legend(Ax, h, Labels, 'Location', Location, 'Box', 'off', ...
   'FontName', S.FontName, 'FontSize', S.LegendFontSize, 'AutoUpdate', 'off');
lgd.ItemTokenSize = [12 6];
if any(strcmpi(Location,{'north','south'}))
   lgd.Orientation = 'horizontal';
end
set(Ax,'Position',Pos);                     % Keep the axes box.

end % lgd = legendCm(...)
