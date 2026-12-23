%% Compute the eigensystem of the post-learning (close-loop) synaptic matrix 
%  and the residues and poles of the spatiotemporal Laplace Transform
%  (stLT) of the reconstructed output stream (closed-loop configuration,
%  a.k.a. the digital twin), with the decomposition published in
%  (Di Antonio et al., Adv Sci 2026), i.e. as in
%  3.rsfMRIReconstruction/ResiduesAndPolesLRNN_ClosedLoop.m; then plot
%  residues & poles.
%
% Relies on Options, Net, Wout, tLP and rLP produced in the workspace by
% testSinusReconstrLRNN. Refactored version of 
% ObsoleteMaterials/0.SinusoidReconstruction/ResiduesAndPolesLRNN_ClosedLoop.m:
% the stLT computation and the plots are now functions of MatlabLibrary.
%
%  Copyright 2025-2026 Maurizio Mattia 
%  Version: 3.0 - Dec. 19, 2026 - Published stLT decomposition (see
%     stLTResidues v2.0): residues LTJ(n) = (Wout*V(:,n))*(W(:,n)'*X0)
%     from the single initial state X0 at the end of the learning period
%     (= beginning of the autonomous test), instead of one row per
%     learning sample with right/left eigenvectors swapped. Figures as in
%     3.rsfMRIReconstruction (ResiduesAndPoles.pdf/.fig and
%     ResiduesAndPoles_vsModes.pdf). Dec. 20, 2026: observable labeled x
%     (notation of the tutorial), no title. Previous version in
%     OldVers/ResiduesAndPolesLRNN_ClosedLoop_v1.m.
%  Version: 2.1 - Dec. 19, 2026 - Notation of the reports: J -> W,
%     JExt -> Win, JOut -> Wout, Nu -> r. Previous version in
%     OldVers/ResiduesAndPolesLRNN_ClosedLoop_v0.m.
%  Version: 2.0 - Nov. 17, 2026 - Refactored into functions.
% 

% Make the shared refactored library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

nt = numel(tLP);             % Last sample of the learning period, i.e.
X0 = rLP(:,nt);              % the initial state of the autonomous test.
Tau = mean(Net.MParam.Tau);

SavePlots = true;

%% Compute the residues and the poles of the stLT of the reconstructed
%  output stream (closed-loop configuration, a.k.a. the digital twin).
plW = Net.CParam.W + Net.CParam.Win*Wout;
[L, Poles, LTJ, V, W] = stLTResidues(plW, Wout, X0, Tau);

%% Show the residues LTJ and the degree of importance of the 
%  corresponding poles.
PlotOpts.SavePlots = SavePlots;
PlotOpts.FigName = 'ResiduesAndPoles';
PlotOpts.DimToInspect = 1;              % The (single) sinusoidal output.
PlotOpts.Rho = Options.StdWinter;       % Radius of the open-loop spectrum.
PlotOpts.Tau = Tau;
PlotOpts.Title = '';
PlotOpts.RowLabel = 'x';
plotStLTPolesResidues(L, Poles, LTJ, PlotOpts);

%% Dominant modes: the expected harmonic oscillator.
[~,ndxDom] = sort(abs(LTJ),'descend');
fprintf('Dominant stLT modes (|residue| ranking):\n')
for k = ndxDom(1:min(4,end))
   fprintf('   pole %+.4g %+.4gi s^-1 (f = %.4g Hz, tau = %.3g s), |residue| = %.3g\n', ...
      real(Poles(k)), imag(Poles(k)), abs(imag(Poles(k)))/(2*pi), -1/real(Poles(k)), abs(LTJ(k)));
end
fprintf('   (input sinusoid: f = %.4g Hz)\n', 1/Options.SinPeriod)
