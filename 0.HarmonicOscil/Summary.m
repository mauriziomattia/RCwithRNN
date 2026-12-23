%% Design a linear RNN and run it stimulated by an input stream, eventually 
%  learning the readout capable to reproduce the input strem.
%  Save all information in 'NetStateInputAndParams.mat'.
%  Figures: TestSinusReconstrLRNN.pdf, StateComplexityPCA.pdf,
%  TestPhasePerformance.pdf.
testSinusReconstrLRNN

%% Compute and plot the LT of the input stream as it is reconstructed by 
%  the lRNN. Relies on the lRNN-based spatiotemporal mode decomposition
%  published in (Di Antonio et al., Adv Sci 2026). The residues and poles
%  are also plotted: ResiduesAndPoles.pdf/.fig, ResiduesAndPoles_vsModes.pdf.
ResiduesAndPolesLRNN_ClosedLoop

%% Check the LT decomposition against the simulated autonomous dynamics:
%  InvLTvsSimulOutput.pdf, InvLTvsSimulUnits.pdf, ModeProjections.pdf.
SanityCheck

%% Compose the figures of the tutorial (Reports/3.Tutorial) from the
%  saved results: TutorialFig1_StateSpace.pdf, TutorialFig2_Forecast.pdf,
%  TutorialFig3_PolesResidues.pdf, TutorialFig4_SanityCheck.pdf.
TutorialFigures

%  Version: 2.1 - Dec. 20, 2026 - Added TutorialFigures. Previous version
%     in OldVers/Summary_v1.m.
%  Version: 2.0 - Dec. 19, 2026 - Added SanityCheck and the list of the
%     produced figures. Previous version in OldVers/Summary_v0.m.
