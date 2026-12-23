function [t_values, y_values] = odeEuler(f, t_span, y0, options)
% Fixed-step Euler integrator for the ODE y' = f(t,y).
%
%  [t_values, y_values] = odeEuler(f, t_span, y0[, options])
%
%  options: structure accepted by odeEuler. The non-standard field 
%  'StepSize' (default 0.01) sets the integration step.
%
%  NOTE: like ode45 and unlike the MATLAB convention, the outputs are 
%  transposed to be consistent with RNNDynamics: t_values is a column 
%  vector of times and y_values has one state vector per row.
%
%  Copyright 2023-2026 Maurizio Mattia 
%  Version: 1.1 - Nov. 17, 2026 - Refactored copy of MatlabLibrary/odeEuler.m.
%     Numerical behavior left unchanged.
% 

    % Extract time parameters
    t0 = t_span(1);
    t_end = t_span(end);
    
    % Extract or set default options
    if nargin < 4 || isempty(options) || ~isfield(options, 'StepSize')
        dt = 0.01;  % Default step size
    else
        dt = options.StepSize;
    end
    
    % Initialize arrays to store results
    t_values = t0:dt:t_end;
    y_values = zeros(length(y0), length(t_values));
    y_values(:, 1) = y0(:);  % Ensure y0 is a column vector
    
    % Perform the Euler method integration
    for i = 2:length(t_values)
        t = t_values(i-1);
        y = y_values(:, i-1);
        y_values(:, i) = y + dt * f(t, y);
    end
    
    % Transpose result for consistency with ode45 output
    y_values = y_values.';
    t_values = t_values.';
end
