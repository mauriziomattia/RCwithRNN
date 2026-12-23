% Test the response properties an echo-state RNN,
% driven by an external scalar sinusoidal input projected in the network 
% via a linear combination of the patterns. 
%
% Refactored version of ObsoleteMaterials/0.SinusoidReconstruction/
% testSinusReconstrLRNN.m: the analysis/learning/plotting steps are now
% functions of MatlabLibrary (shared) or of this folder. The sequence of calls to
% the random number generator is left unchanged, so that with the same
% options (and rng state) results match the reference script.
%
%  Copyright 2025-2026 Maurizio Mattia 
%  Version: 3.1 - Dec. 20, 2026 - Figures with the rules of figureStyle
%     (plotExplainedVariance, plotReconstructedOutput v2.0); Options also
%     appended to 'NetStateInputAndParams.mat' (used by TutorialFigures).
%     Unchanged numerics. Previous version in OldVers/testSinusReconstrLRNN_v4.m.
%  Version: 3.0 - Dec. 19, 2026 - Network integrated with ode45 (RelTol
%     1e-6, AbsTol 1e-9) instead of the fixed-step Euler method (StepSize
%     Tau/20), whose discrete closed loop has poles log(1+dt*p)/dt that
%     differ from the continuous-time stLT poles p. The resampled learning
%     grid (resampleTimeSpan) is now the actual output sampling; the test
%     phase is sampled uniformly with step Tau/20. Change of method:
%     numerical results differ from v2.3. Previous version in
%     OldVers/testSinusReconstrLRNN_v3.m.
%  Version: 2.3 - Dec. 19, 2026 - Saves also the PCA figure
%     (StateComplexityPCA.pdf) and the test-phase performance figure
%     (TestPhasePerformance.pdf, plotTestPhasePerformance, as in
%     3.rsfMRIReconstruction); test-phase data (tTP, rTP, OutTP, OutExpect,
%     NetSelf) appended to 'NetStateInputAndParams.mat'. Unchanged numerics
%     and random draws. Previous version in OldVers/testSinusReconstrLRNN_v2.m.
%  Version: 2.2 - Dec. 19, 2026 - Options.StdJinter -> StdWinter,
%     Options.StdJinput -> StdWin.
%     Previous version in OldVers/testSinusReconstrLRNN_v1.m.
%  Version: 2.1 - Dec. 19, 2026 - Notation of the reports: J -> W,
%     JExt -> Win, JOut -> Wout, NuExt -> xIn, Nu -> r, Net.P -> Net.N
%     (unchanged numerics and random draws). Previous version in
%     OldVers/testSinusReconstrLRNN_v0.m.
%  Version: 2.0 - Nov. 17, 2026 - Refactored into functions.
% 

% Make the shared refactored library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

% Set the network.
Options.NetSize = 100;   % Number of units/modules (N).
Options.Tau = 0.010;     % Single-unit decay constant (inertia) in seconds.
Options.StdWinter = 0.8; % Radius of the eigenavalue distribution of synaptic matrix.
Options.NoiseSD = 0;   % Standard deviation of the Gaussian white noise added to hIn, 0 = no noise.
% Options.NoiseDt = Options.Tau/2;   % Sampling time of endogenous noise (default Tau).

SaveNetState = true;

%% Set the sinusoidal stimulation protocol.
Options.StdWin = 0.0625;
Options.SinPeriod = Options.Tau*20;

%% Test protocol and other params.
% *VERY* important: choose an init. period multiple of the sinus. period.
% To be understood why...
TransientPeriod = 100*Options.Tau;
TransientPeriod = ceil(TransientPeriod/Options.SinPeriod) * Options.SinPeriod;
LearningPeriod = 10*Options.SinPeriod;
TestingPeriod = LearningPeriod;

NoiseForLearning = 0.01; % size of the Gaussian noise to make more 
                         % robust (attractive) the autonomous dynamics.
                         % It is the fraction of the std(r).

% opts = odeset('MaxStep',Options.SinPeriod/20);
% Continuous-time integration (ode45), tight tolerances, so that the
% closed-loop dynamics is the one described by the poles of the stLT.
opts = odeset('RelTol',1e-6,'AbsTol',1e-9);
% opts.StepSize = Options.Tau/20;   % Fixed-step Euler (odeEuler), used up to v2.3.
DtTP = Options.Tau/20;              % Sampling step of the test phase.

% Resampling allows to have better performances in computing the Wout.
% Indeed, adding a random reshuffling of the sampling time improves the
% quality of the pseudoinversion to obtain Wout.
ResampleLearnDyn = true;

SaveFigures = true;
PlotFigures = true;

%% Sets the network.
Net = setLinearRNN(Options);

%% Sets the stimulation protocol.
Net.CParam.Win = Options.StdWin*randn(Net.N,1);
xIn{1} = @(t) sin(2*pi*t/Options.SinPeriod);

%% Numerically integrate the network dynamics.
% Net.t = 0;
Net.t = -TransientPeriod; % This to set at t = 0 the beginning of the learning period.
Net.r = zeros(size(Net.r));

% Stimulation training + learning. Learning period is used to fit Wout.
% At the end, t = 0 is set to be the beginning of learning period.
TSpan = LearningPeriod;

% Settings to randomly resample the integrated dynamics: improves the fit of Wout.
if ResampleLearnDyn
   Dt = Options.Tau/5;
   % NOTE: the number of samples is computed on the learning period only,
   % as in the reference script (the transient makes the actual span
   % longer, hence the effective sampling step is slightly larger than Dt).
   TSpan = resampleTimeSpan(Net.t, TSpan, Dt, ceil(LearningPeriod/Dt)+1);
end

% Integrate the forced network dynamics (transient + learning).
[t, r, Net] = RNNDynamics(Net, TSpan, xIn, opts);
% t = t - TransientPeriod;
% Net.t = Net.t - TransientPeriod;

%% Select the samples within the learning period.
ndxLP = find(t>=0 & t<=LearningPeriod);
tLP = t(ndxLP);
rLP = r(:,ndxLP);

%% Perform PCA and estimate the complexity of the activity space.
% PThreshold = 1e-10;
PThreshold = 1e-3;

SimuData.PCA = estimateStateComplexity(rLP', PThreshold);

if PlotFigures
   PCAOpts.SavePlots = SaveFigures;
   PCAOpts.FigName = 'StateComplexityPCA';
   plotExplainedVariance(SimuData.PCA.p, [], PCAOpts);
end

%% Learn the weights "Wout" to readout the wanted observable.
OutOrig = xIn{1}(tLP);
Wout = fitLinearReadout(OutOrig, rLP, NoiseForLearning);
OutReconstr = Wout*rLP;

Perf = reconstrPerformance(OutOrig, OutReconstr);
SimuData.RMSE = Perf.RMSE;
SimuData.NormRMSE = Perf.NormRMSE;
SimuData.MeanWout = mean(Wout);
SimuData.StdWout = std(Wout);
SimuData.MeanOverlaps = mean(rLP,2);
SimuData.StdOverlaps = std(rLP,0,2);

%% Save network parameters and state, with inferred readout
if SaveNetState
   save('NetStateInputAndParams.mat','Net','tLP','rLP', ...
           'OutOrig','OutReconstr','Wout','SimuData', ...
           'TransientPeriod','LearningPeriod','NoiseForLearning');
end

%% Incorporates the learnt synaptic matrix and test the autonomous dynamics.
NetSelf = setClosedLoopRNN(Net, Wout);

% Simulation period to be used for learning.
% Uniform sampling with step DtTP (with ode45 a scalar TestingPeriod would
% return the adaptive integration steps).
[tTP, rTP, NetSelf] = RNNDynamics(NetSelf, NetSelf.t + (0:DtTP:TestingPeriod), [], opts);

% Read out.
OutTP = Wout*rTP;

% Compute performance of autonomous learnt dynamics (testing phase).
OutExpect = xIn{1}(tTP);
PerfPost = reconstrPerformance(OutExpect, OutTP);
SimuData.RMSEpost = PerfPost.RMSE;
SimuData.NormRMSEpost = PerfPost.NormRMSE;

% Append the test-phase data (needed by ResiduesAndPolesLRNN_ClosedLoop
% and SanityCheck).
if SaveNetState
   save('NetStateInputAndParams.mat','NetSelf','tTP','rTP','OutTP','OutExpect', ...
        'SimuData','Options','-append');
end

%% Plot figures, if wanted.
if PlotFigures
   PlotData.tLP = tLP;
   PlotData.OutOrig = OutOrig;
   PlotData.OutReconstr = OutReconstr;
   PlotData.tTP = tTP;
   PlotData.OutTP = OutTP;
   plotReconstructedOutput(PlotData, Options, SaveFigures);

   % Expected vs reproduced output on the test phase, and performances.
   PerfOpts.SavePlots = SaveFigures;
   PerfOpts.FigName = 'TestPhasePerformance';
   PerfOpts.RowLabel = 'y';
   SimuData.TestPerf = plotTestPhasePerformance(tTP, OutExpect, OutTP, PerfOpts);
end % if PlotFigures
