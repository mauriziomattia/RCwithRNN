function S = figureStyle()
%
%  S = figureStyle()
%
%  Layout and style rules shared by all the figures of the project
%  (reports, tutorial, papers). Sizes are in centimeters, fonts in
%  points. Figures are composed at their final size and printed without
%  any rescaling (see figureCm, axesCm, printFigureCm), so that they must
%  be included in LaTeX with their natural size (\includegraphics{...}
%  with no width/scale option): only in this way line widths and font
%  sizes are the nominal ones and homogeneous across figures.
%
%  Rules:
%   - axes boxes (inner position, [width height]): approximately square
%     panels 3 x 3 cm (AxSquare), horizontal panels 6 x 3 cm
%     (AxHorizontal), rectangular panels 4 x 3 cm (AxRectangular);
%   - all text 7 pt (FontSize), legends 6 pt (LegendFontSize);
%   - panel labels a, b, c, ... in Nature Communications style:
%     lowercase, boldface, 10 pt (PanelLabelFontSize), see panelLabel;
%   - axes line width 0.5 pt (AxesLineWidth), ticks outward, no box;
%   - TeX subscripts ('_') are allowed in figure text, although MATLAB
%     vector export draws the whole string with a smaller font (about 83%
%     of the nominal size): an accepted deviation from the 7 pt / 6 pt
%     rule.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

S.FontName = 'Helvetica';
S.FontSize = 7;                % [pt] all text: ticks, labels, titles.
S.LegendFontSize = 6;          % [pt] legends.
S.PanelLabelFontSize = 10;     % [pt] panel labels (bold).
S.AxesLineWidth = 0.5;         % [pt] axes lines.
S.LineWidth = 0.75;            % [pt] default width of plotted lines.
S.MarkerSize = 4;              % [pt] default marker size.

S.AxSquare = [3 3];            % [cm] [width height] of the axes boxes.
S.AxHorizontal = [6 3];
S.AxRectangular = [4 3];

S.MarginLeft = 1.4;            % [cm] room for tick labels and y-label.
S.MarginBottom = 1.0;          % [cm] room for tick labels and x-label.
S.MarginTop = 0.6;             % [cm] room for panel labels and titles.
S.MarginRight = 0.4;           % [cm]
S.GapX = 1.6;                  % [cm] horizontal gap between axes boxes.
S.GapY = 1.3;                  % [cm] vertical gap between axes boxes.
S.ColorbarGap = 0.15;          % [cm] gap between axes and colorbar.
S.ColorbarWidth = 0.2;         % [cm]
S.ColorbarRoom = 1.5;          % [cm] room for colorbar, tick labels and label.
S.PanelLabelOffset = [-1.2 0.15];  % [cm] from the top-left corner of the axes box.

end % S = figureStyle()
