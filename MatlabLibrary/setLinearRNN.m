function Net = setLinearRNN(Options)
% The recurrent neural network (RNN) we are setting here has unit with 
% linear input output gain function, i.e., Phi(x) = x.
% Synaptic matrix have synapses stochastically sampled from a Normal
% distribution as in (Sompolinsky et al., PRL 1988).
%
%  Net fields (notation of the reports): N (number of units), MParam.Tau,
%  MParam.hIn (input field), CParam.W (synaptic matrix; the input and
%  readout matrices CParam.Win, CParam.Wout are set by the caller), Phi,
%  Noise, t, r (state of the units).
%
%  Copyright 2025-2026 Maurizio Mattia 
%  Version: 2.2 - Dec. 19, 2026 - Options.StdJinter -> StdWinter,
%     EqualizeJinter -> EqualizeWinter, MeanJself -> MeanWself (also
%     Net.StdWinter). Previous version in OldVers/setLinearRNN_v1.m.
%  Version: 2.1 - Dec. 19, 2026 - Notation of the reports: Net.P -> Net.N,
%     CParam.J -> CParam.W, MParam.IExt -> MParam.hIn (and Options.Iext ->
%     Options.hIn), state Nu -> r (unchanged numerics and random draws).
%     Previous version in OldVers/setLinearRNN_v0.m.
%  Version: 2.0 - Nov. 17, 2026 - Refactored copy of MatlabLibrary/setLinearRNN.m.
%     Numerical behavior and random-number call order left unchanged.
%  Version: 1.0 - Fev. 21, 2023
% 

%% Network parameters.
%
NetSize = Options.NetSize;       % Number of units/modules (N).

if ~isfield(Options,'Tau') % Single-unit decay constant (inertia) in seconds.
   Options.Tau = 1.0; 
end
Tau = Options.Tau;

% if ~isfield(Options,'MaxNu') % This is the maximum output rate and multiplies Phi().
%    Options.MaxNu = 1.0; 
% end
% MaxNu = Options.MaxNu;

% if ~isfield(Options,'UnitSize') % Neurons per module (magnitude of finite-size noise).
%    Options.UnitSize = Inf; 
% end
% UnitSize = Options.UnitSize;

if ~isfield(Options,'hIn') % Offset of the input field, a kind of external input current summed to the recurrent field.
   Options.hIn = 0.0; % as in (Sompolinsky et al., 
end
hIn = Options.hIn;

% if ~isfield(Options,'MeanWself') % 's' param of (Stern et al, 2014), s > 1 -> bistable module.
%    Options.MeanWself = 0.0;      % As in (Sompolinsky et al., PRL 1988) 
% end
% MeanWself = Options.MeanWself;

if ~isfield(Options,'StdWinter') % 'g' param of (Stern et al, 2014) and (Sompolinsky et al., PRL 1988).
   Options.StdWinter = 1.0;      % the state r = 0 of the network is unstable.
end
StdWinter = Options.StdWinter;

if ~isfield(Options,'EqualizeWinter') % if 1, sets the rows of the synaptic matrix to have 0 mean and 1 as standard deviation.
   Options.EqualizeWinter = 0;      
end
EqualizeWinter = Options.EqualizeWinter;

if ~isfield(Options,'NoiseSD') % Are endogenous noise params provided?
   Options.NoiseSD = 0;
end

%% Network setting with random definition ...
%
Net.N = NetSize; % Number of units/modules.
% Net.MParam.N    = repmat(UnitSize,Net.N,1);
Net.MParam.Tau  = repmat(Tau,Net.N,1);      % [ms].
% Net.MParam.Tarp = repmat(1/MaxNu,Net.N,1);  % 1/Tarp set the maximum firing rate.
Net.MParam.hIn = repmat(hIn,Net.N,1);     % External current.

Net.CParam.W = randn(Net.N,Net.N);

if EqualizeWinter
   for m = 1:Net.N
      ndx = [1:m-1 m+1:Net.N];
      Net.CParam.W(m,ndx) = Net.CParam.W(m,ndx) - mean(Net.CParam.W(m,ndx));
      Net.CParam.W(m,ndx) = Net.CParam.W(m,ndx)/std(Net.CParam.W(m,ndx));
   end
end

Net.CParam.W = Net.CParam.W*StdWinter/sqrt(Net.N);
% Net.CParam.W = Net.CParam.W*StdWinter;
% Net.CParam.W = Net.CParam.W .* sqrt(repmat(Net.MParam.Tarp/Net.N,1,Net.N)); % normalization 

% ndxSelf = 1:Net.N+1:Net.N^2;
% Net.CParam.W(ndxSelf) = ones(size(ndxSelf))*MeanWself;
% Net.CParam.W(ndxSelf) = Net.CParam.W(ndxSelf).*Net.MParam.Tarp';

Net.StdWinter = StdWinter;
% Net.MeanWself = MeanWself;

% Set the linear input-output gain function.
Net.Phi = @(r,Net) Net.CParam.W*r + Net.MParam.hIn; 

%% Set the parameters of the endogenous noise, if any.
%
if Options.NoiseSD > 0
   Net.Noise.SD = Options.NoiseSD;
   if isfield(Options,'NoiseDt')
      Net.Noise.dt = Options.NoiseDt;
   end
else
   Net.Noise = []; % No noise.
end

%% Set the initial condition of the network dynamics (t = 0 and r = 0).
%
Net.t = 0;
Net.r = zeros(Net.N,1);
