function [force] = A_to_force(A)

% geometric parameters
l = 0.2;
w = 0.05;
S = l*w;
reff = 0.1;

T = 0.5;

% hydrodynamic parameters
CLmax = 0.92;
CDmax = 1.12; 
rho = 1025;

% time laws of gamma and gammadot
t = 0:0.01:3*T;
gammadot = 2*A*pi*sin(4*pi*t);
gamma = -(A/2)*cos(4*pi*t);

% velocity of the flow
vinf = l*A/(T*sin(A/2));    % inflow
vnorm = reff*gammadot;      % normal to the paddle

U = zeros(length(t),1);
beta = zeros(length(t),1);
alfa = zeros(length(t),1);

% forces
L = zeros(length(t),1);
D = zeros(length(t),1);

fx = zeros(length(t),1);
fz = zeros(length(t),1);

for i = 1:length(t)
    U(i) = sqrt(vnorm(i)^2+vinf^2-2*vnorm(i)*vinf*sin(gamma(i)+pi));
    alfa(i) = -gamma(i)-pi+atan2(vnorm(i)*cos(gamma(i)+pi),vinf-vnorm(i)*sin(gamma(i)+pi));    
    beta(i) = gamma(i)+alfa(i);

    L(i) = 0.5*rho*S*U(i)^2*CLmax*sin(2*alfa(i));
    D(i) = 0.5*rho*S*U(i)^2*CDmax*(1-cos(2*alfa(i))); 

    fx(i) = D(i)*sin(beta(i)) + L(i)*sin(beta(i)+pi/2); % ho cambiato il segno di pi/2
    fz(i) = D(i)*cos(beta(i)) + L(i)*cos(beta(i)+pi/2); 
end

% figure(1)
% plot(t,fx)
% grid on
% 
% figure(2)
% plot(t,fz)
% grid on

fx_mean = mean(fx);
fz_mean = mean(fz);

force = sqrt(fx_mean^2+fz_mean^2);

end

