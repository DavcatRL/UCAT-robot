function [tetadot,Phi] = regressor(eta,ni,vm,vmd,delta)
u = ni(1);
v = ni(2);
w = ni(3);
p = ni(4);
q = ni(5);
r = ni(6);

% Inertia
Phi_M = [zeros(6,1), diag(vmd), zeros(6,12)];

% Damping
Phi_D = [zeros(6,7), diag([vm(1),vm(2),vm(3),vm(4),vm(5),vm(6)]), diag([vm(1)*abs(u),vm(2)*abs(v),vm(3)*abs(w),vm(4)*abs(p),vm(5)*abs(q),vm(6)*abs(r)])];

% Coriolis
phi_c = [0  0        v*vm(6) -w*vm(5)  0        0        0;
         0 -u*vm(6)  0        w*vm(4)  0        0        0;
         0  u*vm(5) -v*vm(4)  0        0        0        0;
         0  0        v*vm(3) -w*vm(2)  0        q*vm(6) -r*vm(5);
         0 -u*vm(3)  0        w*vm(1) -p*vm(6)  0        r*vm(4);
         0  u*vm(2) -v*vm(1)  0        p*vm(5) -q*vm(4)  0];
Phi_C = - [phi_c, zeros(6,12)];

% Restoring forces
RqT = R(eta)';
Phi_G = zeros(6,19);
Phi_G(4,1) = RqT(2,3);
Phi_G(5,1) = -RqT(1,3);

Phi = Phi_M + Phi_D + Phi_C + Phi_G;
gamma = ones(19,1);
Gamma = diag(gamma);
Gamma_modified = 0.1*diag(gamma);
tetadot = - Gamma \ Phi' * delta;


end

function rot = R(eta)
r = eta(4);
p = eta(5);
y = eta(6);

cr = cos(r);
sr = sin(r);
cp = cos(p);
sp = sin(p);
cy = cos(y);
sy = sin(y);

rot = [cy*cp -sy*cr+cy*sp*sr  sy*sr+cy*sp*cr;
       sy*cp  cy*cr+sy*sp*sr -cy*sr+sy*sp*cr;
      -sp     cp*sr           cp*cr];
end