clc;
clear;
close all; 

% fin 1: FR
psi1 = -pi/6;

% fin 2: RR
psi2 = -psi1-pi;

% fin 3: FL
psi3 = -psi1;

% fin 4: RL    
psi4 = psi1+pi;

project_path = fileparts(mfilename("fullpath"));
addpath(fullfile(project_path, 'dynamics'));
addpath(fullfile(project_path, 'controller'));
addpath(fullfile(project_path, 'fins'));

% The `traj_generator` function takes two arguments: the type of trajectory 
% selected from among those available and its maximum duration.
% Available trajectory types:
% 1 - simple circular trajectory con the xy plane;
% 2 - ellipsoidal trajectory of the paper;
% 3 - ramp along the x-coordinate with a sign reversal of the velocity to test the reorientation of the fins
[pc_ts,po_ts,dp_ts,ddp_ts,dt,p0,fins0] = traj_generator(2,110);

shift = [0.2; 0.2; 0.2; 0; 0; 0.1];  
p0err = p0 + shift;                  % little initial error
p0switch = p0 + [0;0;0;0;0;6.11];    % initial yaw error to test the switch
load('inverse_tab.mat');

% noise power
sigma = [0.002*ones(3,1); 0.0017*ones(3,1)]; % tabulated values 
np = sigma.^2 * dt;                          % = [4e-8 x3; 2.89e-8 x3]

% adaptive law parameter values
theta_true = [9.3195; 59; 40; 168; 0.2843; 1.6698; 2.8179; ...
              18.542; 100.7; 10.61; 0; 0; 2.313; 21.98; 260; 161; ...
              3.4244; 2.1014; 0.7226];
theta_start = [7.8; 51; 35; 155; 0.23; 1.52; 2.45; 16.7; 92.7; ...
               9.1; 0.3; 0.4; 2.18; 19.5; 280; 180; 3.64; 2.21; 0.91];
theta_start_modified = [18; 28; 75; 90; 0.48; 3; 1.1; 35; 10; 18; 0.8; 0.8; ...
                        4.5; 3; 50; 20; 1; 4; 0.2];
