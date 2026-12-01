function [pc_ts,po_ts,dp_ts,ddp_ts,dt,p0,fins0] = traj_generator(traj,T)

dt = 0.01;
t = (0:dt:T)';
fins0 = zeros(4,1); % initial angles of the fins

% positions
p = zeros(length(t),6);
p0 = zeros(6,1);

% velocities
dp = zeros(length(t),6);

% accelerations
ddp = zeros(length(t),6);

if traj == 1    
    % circular trajectory on the xy plane
    
    v = 0.15;
    om = 0.05;
    R = v/om;

    for k = 1:length(t)
        % positions
        p(k,1) = R*cos(om*t(k));
        p(k,2) = R*sin(om*t(k));
        p(k,6) = om*t(k)+pi/2;

        % velocities
        dp(k,1) = -om*R*sin(om*t(k));
        dp(k,2) =  om*R*cos(om*t(k));
        dp(k,6) =  om;

        % accelerations
        ddp(k,1) = -om^2*R*cos(om*t(k));
        ddp(k,2) = -om^2*R*sin(om*t(k));
        ddp(k,6) =  0;
    end

    p0 = p(1,:)';

elseif traj == 2
    % Ellipse of the paper
    % parameters
    Ax = 1.75;
    Ay = 1.0;
    Az = 0.2;
    wx = 0.06;
    wy = 0.06;
    wz = 0.03;
    t_star = 0.2;
    x_star = zeros(length(t),1);
    y_star = zeros(length(t),1);
    psi_wrap = zeros(length(t),1);

    for k = 1:length(t)
        % positions
        p(k,1) = Ax*(1-cos(wx*t(k)));
        p(k,2) = Ay*sin(wy*t(k));
        p(k,3) = Az*(1-cos(wz*t(k)));

        x_star(k) = Ax*(1-cos(wx*(t(k)+t_star)));
        y_star(k) = Ay*sin(wy*(t(k)+t_star));
    
        % velocities
        dp(k,1) = Ax*wx*sin(wx*t(k));
        dp(k,2) = Ay*wy*cos(wy*t(k));
        dp(k,3) = Az*wz*sin(wz*t(k));
    
        % accelerations
        ddp(k,1) =  Ax*(wx^2)*cos(wx*t(k));
        ddp(k,2) = -Ay*(wy^2)*sin(wy*t(k));
        ddp(k,3) =  Az*(wz^2)*cos(wz*t(k));
    end

    for k = 1:length(t)
        psi_wrap(k) = atan2((y_star(k)-p(k,2)),(x_star(k)-p(k,1)));
    end
    p(:,6) = unwrap(psi_wrap);
    dp(:,6) = gradient(p(:,6),dt);
    ddp(:,6) = gradient(dp(:,6),dt);

    p0 = p(1,:)';
    % fins0 = [pi/2;-pi/2;-pi/2;pi/2;];

elseif traj == 3
    % ramp along the x-coordinate with a sign change in velocity
    vx1 = 0.2; vx2 = -0.2;
    quart_traj = (length(t)-1)/4;
    for k = 1:quart_traj
        tk = t(k);
        p(k,1)   = vx1*tk;
        p(k,2)   = 0;
        p(k,3)   = 0;
        dp(k,1)  = vx1;
        dp(k,2)  = 0;
        dp(k,3)  = 0;
        ddp(k,1) = 0;
        ddp(k,2) = 0;
        ddp(k,3) = 0;
        p(k,4:6) = [0 0 0];
    end
    tswitch = tk;
    for k = quart_traj+1:length(t)
        tk = t(k)-2*tswitch;
        p(k,1)   = vx2*tk;
        p(k,2)   = 0;
        p(k,3)   = 0;
        dp(k,1)  = vx2;
        dp(k,2)  = 0;
        dp(k,3)  = 0;
        ddp(k,1) = 0;
        ddp(k,2) = 0;
        ddp(k,3) = 0;
        p(k,4:6) = [0 0 0];
    end

    dp(:,4:6)  = 0;
    ddp(:,4:6) = 0;
    p0 = p(1,:)';
end

    

%% Graphs
figure;

subplot(3,1,1);
plot(t,p,'LineWidth',2);
grid on;
ylabel('Posizione [m]');
legend('$x(t)$','$y(t)$','$z(t)$','$\phi(t)$','$\theta(t)$','$\psi(t)$', ...
    'Interpreter','latex', ...
    'Location','northoutside', ...
    'Orientation','horizontal');

subplot(3,1,2);
plot(t,dp,'LineWidth',2);
grid on;
ylabel('Velocità [m/s]');
legend('$\dot{x}(t)$','$\dot{y}(t)$','$\dot{z}(t)$','$\dot{\phi}(t)$','$\dot{\theta}(t)$','$\dot{\psi}(t)$', ...
    'Interpreter','latex', ...
    'Location','northoutside', ...
    'Orientation','horizontal');

subplot(3,1,3);
plot(t,ddp,'LineWidth',2);
grid on;
ylabel('Accelerazione [m/s^2]');
xlabel('Tempo [s]');
legend('$\ddot{x}(t)$','$\ddot{y}(t)$','$\ddot{z}(t)$','$\ddot{\phi}(t)$','$\ddot{\theta}(t)$','$\ddot{\psi}(t)$', ...
    'Interpreter','latex', ...
    'Location','northoutside', ...
    'Orientation','horizontal');

pc_ts = timeseries(p(:,1:3),t);
po_ts = timeseries(p(:,4:6),t);

dp_ts = timeseries(dp,t);
ddp_ts = timeseries(ddp,t);

end

