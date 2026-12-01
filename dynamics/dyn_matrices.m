function [M,Crb,Ca,G,D] = dyn_matrices(ni,ni_r,p_ang)
% 
% ni    : vector of twist in body frame
% ni_r  : relative twist between the vehicle and the fluid in the body frame
% p_ang : current angular position in world frame

dpb_b = ni(1:3);
omegab_b = ni(4:6);

dpr_b = ni_r(1:3);
omegar_b = ni_r(4:6);

roll = p_ang(1);
pitch = p_ang(2);
% yaw = p_ang(3);

% Inertia
m = 19;
I = diag([0.1574, 0.4646, 0.5115]);
Madd = diag([40, 21, 149, 0.1269, 1.2052, 2.3064]);

M = [m*eye(3) zeros(3,3); zeros(3,3) I] + Madd;

% Coriolis
% rigid-body term: depends on the absolute velocity ni
Crb = [zeros(3,3) -m*S(dpb_b);
      -m*S(dpb_b) -S(I*omegab_b)];

% hydrodynamic term: depends on the velocity relative to the fluid, ni_r = ni - ni_c. If ni_c = 0, it depends only on the absolute velocity
Ca = [zeros(3,3)                -S(Madd(1:3,1:3)*dpr_b);
     -S(Madd(1:3,1:3)*dpr_b)    -S(Madd(4:6,4:6)*omegar_b)];

% Restoring forces : the robot is designed in order to have B = W = m*g
g = 9.81;
G = [0; 0; 0; 0.05*m*g*cos(pitch)*sin(roll); 0.05*m*g*sin(pitch); 0];

% Damping
% hydrodynamic term: depends on the velocity relative to the fluid, ni_r = ni - ni_c. If ni_c = 0, it depends only on the absolute velocity
Dl = diag([18.542, 100.7, 10.61, 0, 0, 2.313]);
Dnl = diag([21.98*abs(dpr_b(1)), 260*abs(dpr_b(2)), 161*abs(dpr_b(3)), 3.4244*abs(omegar_b(1)), 2.1014*abs(omegar_b(2)), 0.7226*abs(omegar_b(3))]);
D = Dl + Dnl;

end


function [skew] = S(v)
skew = [0    -v(3)   v(2);
        v(3)  0     -v(1);
       -v(2)  v(1)      0];
end