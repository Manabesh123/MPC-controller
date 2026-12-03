function [ o ] = ObjectiveFunction ( x )

global K1 K2 K3 N1 K4 K5 K6 N2
K1=x(1,1);
K2=x(1,2);
K3=x(1,3);
N1=x(1,4);
K4=x(1,5);
K5=x(1,6);
K6=x(1,7);
N2=x(1,8);

simOut = sim('adaptive_mpc_vs_mpc_vs_pid.slx', 20);

% ITAE is logged by the model as a timeseries inside SimulationOutput.
itaeSignal = simOut.ITAE;
o = max(itaeSignal.Data(:));

end
