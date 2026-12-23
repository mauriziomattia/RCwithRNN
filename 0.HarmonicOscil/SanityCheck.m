%% Sanity check of the spatiotemporal Laplace Transform (stLT) of the
%  closed-loop lRNN reproducing the sinusoid (harmonic oscillator): the
%  inverse stLT from residues and poles is compared with the simulated
%  autonomous dynamics of the test phase, at the level of the readout,
%  of the unit activities and of the projections on the eigenmodes. As
%  in 3.rsfMRIReconstruction/SanityCheck.m (Di Antonio et al., Adv Sci
%  2026). Produces InvLTvsSimulOutput.pdf, InvLTvsSimulUnits.pdf and
%  ModeProjections.pdf.
%
% Relies on tTP, rTP, OutTP (testSinusReconstrLRNN) and on X0, LTJ,
% Poles, V, W (ResiduesAndPolesLRNN_ClosedLoop) in the workspace.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 19, 2026 - Adapted from
%     3.rsfMRIReconstruction/SanityCheck.m.
% 

% Make the shared refactored library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

SavePlots = true;

% The residues must refer to the initial state of the test phase.
fprintf('Initial state of the test vs X0 of the stLT: max |diff| = %.3g\n', ...
   max(abs(rTP(:,1) - X0)));

CheckOpts.SavePlots = SavePlots;
CheckOpts.DimsToInspect = 1;    % The (single) sinusoidal output.
CheckOpts.nt = 100;             % Sample of the test phase for the units.
StLTCheck = plotStLTSanityCheck(tTP, OutTP, rTP, LTJ, Poles, V, W, CheckOpts);
