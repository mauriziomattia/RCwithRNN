function [t, r, Net] = RNNDynamics(Net, TimeSpan, xIn, ODESolverOpts)
%
%  [t, r, Net] = RNNDynamics(Net, TimeSpan, [, xIn[, ODESolverOpts]])
%
%  Net: defintion of the RNN to be simulated. It must contain also the
%     initial state Net.r at time Net.t.
%  TimeSpan: Time interval where to integrated the RNN dynamics. It is an 
%     array of reals [t0 t1 t2 ... tf]. If TimeSpan is a scalar the interval 
%     to integrate is assumed to be [0 TimeSpan]+Net.t.
%  xIn: an array of cubic splines or linearly interpolated time series or
%     an array of cells to griddedInterpolant modeling the time course of 
%     external inputs. If an array of cells is provided each cell is a 
%     function obtained as 
%        xIn{1} = griddedInterpolant(t,xIn(1,:),'previous');
%        xIn{2} = griddedInterpolant(t,xIn(2,:),'previous');
%        ...
%     This is particularly useful if sparse in time values for the input
%     are provided and no smoothing/linear interpolation is allowed.
%  ODESolverOpts: if any, this a structure containing the additional 
%     parameters/options to be passed to the ODE solver. It is produced by 
%     using the built-in function odeset(). The non-standard field 
%     'StepSize' switches integration to the fixed-step Euler method 
%     (odeEuler) with the given step.
%
%  Stochastic fluctuations of the activity are now taken into account if
%  the Net field 'Noise' exists. In this case it has to be a structure with
%  the following fields: 'SD' (positive real), 'dt' (positive real) and
%  'External' (boolean, true or false).
%
%  Outputs: t (row vector) and r (units x samples), as in ode45 convention.
%  Net is returned with the final state of the integration (Net.t, Net.r).
%
%  Copyright 2013-2026 Maurizio Mattia 
%  Version: 2.6 - Dec. 19, 2026 - Notation of the reports: state Nu -> r,
%     input NuExt -> xIn, Net.CParam.JExt -> Win, Net.MParam.IExt -> hIn,
%     Net.P -> Net.N (unchanged numerics and random-number call order).
%     Previous version in OldVers/RNNDynamics_v0.m.
%  Version: 2.5 - Nov. 17, 2026 - Refactored copy of MatlabLibrary/RNNDynamics.m.
%     Numerical behavior and random-number call order left unchanged.
%  Version: 2.4 - Oct. 21, 2023 - Generic gain function.
%  Version: 2.3 - Dec. 7, 2019 - choice between internal and external noise.
%  Version: 2.2 - Nov. 29, 2019 - allows user defined time sampling.
%  Version: 2.1 - Nov. 16, 2019 - endogenous noise introduced.
%  Version: 2.0 - Oct. 29, 2019 - makes use of the ode45() function.
% 

% Parameter processing.
if nargin < 3 || isempty(xIn) % External input.
   xIn = [];
elseif size(Net.CParam.Win,2) ~= numel(xIn)
   error('Num. of rows in xIn does not match the columns of Net.CParam.Win')
end

if numel(TimeSpan) == 1
   TimeSpan = [0 TimeSpan]+Net.t;
end

% Endogenous noise for each unit of the network.
if ~isfield(Net,'Noise')
   Net.Noise = [];
else
   if ~isempty(Net.Noise)
      if Net.Noise.SD > 0 % This condition is necessary to instantiate the endogenous noise.
         if ~isfield(Net.Noise,'dt') % Set default sampling step of noise.
            Net.Noise.dt = min(Net.MParam.Tau);
         end
         Net.Noise.t = TimeSpan(1):Net.Noise.dt:(TimeSpan(end)+Net.Noise.dt);
         % WARNING: This accelerates numerical integration but can overload the memory.
         if ~isfield(Net.Noise,'External') % Set endogenous or external noise.
            Net.Noise.External = true;
         end
         if Net.Noise.External
            Net.Noise.GWN = Net.Noise.SD * randn(numel(xIn),numel(Net.Noise.t));
         else
            Net.Noise.GWN = Net.Noise.SD * randn(Net.N,numel(Net.Noise.t));
         end
      end
   end
end

OriginalhIn = Net.MParam.hIn;

if nargin < 4
   ODESolverOpts = [];
end

% Integration of the RNN dynamics.
if isfield(ODESolverOpts,'StepSize')
   [t,r] = odeEuler(@(t,r) odeRNN(t,r,Net,xIn),TimeSpan,Net.r,ODESolverOpts);
else
   % Non-stiff dyn. syst., Runge-Kutta 4-5.
   [t,r] = ode45(@(t,r) odeRNN(t,r,Net,xIn),TimeSpan,Net.r,ODESolverOpts);
   % % Solve stiff diff. eq., use splines.
   % [t,r] = ode15s(@(t,r) odeRNN(t,r,Net,xIn),TimeSpan,Net.r,ODESolverOpts);
end
% [t,r] = ode78(@(t,r) odeRNN(t,r,Net,xIn),TimeSpan,Net.r,ODESolverOpts);
% [t,r] = ode113(@(t,r) odeRNN(t,r,Net,xIn),TimeSpan,Net.r,ODESolverOpts);

% Reshape integration results.
t = t';
r = r';

% Restore original values and final state of the system...
Net.MParam.hIn = OriginalhIn;
Net.r = r(:,end);
Net.t = t(end);

end % [t, r, Net] = RNNDynamics(...)


%% Time gradient of the ODE to integrate the RNN.
%
function drdt = odeRNN(t,r,Net,xIn)

% Compute the contribution of the external input.
if ~isempty(xIn)
   lxIn = zeros(size(Net.CParam.Win,2),1);
   if isstruct(xIn)
      for k = 1:numel(lxIn)
         lxIn(k) = fnval(xIn(k),t);
      end
   else
      for k = 1:numel(lxIn)
         lxIn(k) = xIn{k}(t);
      end
   end
   Net.MParam.hIn = Net.CParam.Win*lxIn;
end

% Compute the additional endogenous and/or external noise.
if ~isempty(Net.Noise)
   ndx = ceil((t - Net.Noise.t(1))/Net.Noise.dt)+1;
   if Net.Noise.External
      Net.MParam.hIn = Net.MParam.hIn + Net.CParam.Win*Net.Noise.GWN(:,ndx);
   else
      Net.MParam.hIn = Net.MParam.hIn + Net.Noise.GWN(:,ndx);
   end
end

% Compute the gradient.
drdt = (Net.Phi(r, Net) - r) ./ Net.MParam.Tau;

end
