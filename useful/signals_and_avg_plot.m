% script per plottare una variabile oscillante e la sua media assieme su
% una finestra temporale ridotta
clc;
close all;

%% Parametri
componenti = [2 3 6];  % Componenti da visualizzare
t_start = 20;          % Inizio finestra temporale
t_end = 22;            % Fine finestra temporale

dt = 0.01;
N = 50;

% Ritardo del FIR a 50 coefficienti uniformi
delay = (N-1)/2 * dt;   % 0.245 s

%% Estrazione dei dati
t = taureal.Time;
x = squeeze(taureal.Data).';

tm = taurealm.Time;
xm = squeeze(taurealm.Data).';

%% Selezione dei campioni
idx = (t >= t_start) & (t <= t_end);

% Seleziono i campioni della media prima della finestra,
% perché successivamente li traslo in avanti di delay
idxm = (tm >= t_start-delay) & ...
    (tm <= t_end-delay);

%% Creazione figura
figure;
hold on;
grid on;
box on;

colori = lines(length(componenti));

%% Plot
for i = 1:length(componenti)

    j = componenti(i);

    % Segnale originale: linea continua
    plot(t(idx), x(idx,j), ...
        'Color', colori(i,:), ...
        'LineWidth', 1.2, ...
        'DisplayName', sprintf('$\\tau_{real,%d}(t)$',j));

    % Media compensata: linea tratteggiata
    plot(tm(idxm) + delay, xm(idxm,j), ...
        '--', ...
        'Color', colori(i,:), ...
        'LineWidth', 2, ...
        'DisplayName', sprintf('$\\bar{\\tau}_{real,%d}(t)$',j));

end

%% Formattazione
xlim([t_start t_end]);

xlabel('Tempo [s]');
ylabel('Ampiezza');

legend('Interpreter','latex', ...
    'Location','southoutside', ...
    'Orientation','horizontal');

title('Comparison of Original Signals and Moving Averages');

