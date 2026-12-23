function printFigureCm(Fig, FigName)
%
%  printFigureCm(Fig, FigName)
%
%  Print the figure Fig (created by figureCm) as vector PDF FigName.pdf,
%  on a paper of exactly the figure size, i.e. without any rescaling. The
%  PDF must be included in LaTeX at its natural size (no width/scale
%  option), so that line widths and fonts keep their nominal values.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

Units = get(Fig,'Units');
set(Fig,'Units','centimeters');
FigPos = get(Fig,'Position');
set(Fig,'Units',Units);
PaperSize = get(Fig,'PaperSize');
if any(abs(FigPos(3:4) - PaperSize) > 0.01)
   warning('printFigureCm:Rescaling', ...
      'Figure size (%.2f x %.2f cm) differs from paper size (%.2f x %.2f cm): the PDF will be rescaled', ...
      FigPos(3:4), PaperSize);
end
print(Fig, '-dpdf', '-vector', FigName);

end % printFigureCm(...)
