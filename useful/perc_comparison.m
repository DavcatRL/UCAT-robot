% Script per valutare il contributo percentuale di tauregr
% rispetto alla somma dei moduli dei due contributi

clc;
close all;

%% Parametri
componenti = [1 2 3 4 5 6];
t_start = 0;
t_end = 110;

dt = 0.01;
Tmedia = 0.5;
Nmedia = round(Tmedia/dt);  % 50 campioni

Ncampioni = 11001;

%% Estrazione dati
t = taudes.Time(:);
td = squeeze(taudes.Data).';
tr = squeeze(tauregr.Data).';

% Selezione intervallo temporale
t = t(1:Ncampioni);
td = td(1:Ncampioni,:);
tr = tr(1:Ncampioni,:);

%% Calcolo contributo aggiuntivo
textra = td - tr;

%% Percentuale relativa istantanea
den = abs(tr) + abs(textra);

percentuale = nan(size(td));

idx_validi = den > 1e-12;

percentuale(idx_validi) = ...
    abs(tr(idx_validi)) ./ den(idx_validi) * 100;

%% Media mobile centrata su 0.5 s
% La media mobile ignora eventuali valori NaN
percentuale_media = movmean(percentuale, Nmedia, 1, 'omitnan');

%% Selezione intervallo temporale
idx = (t >= t_start) & (t <= t_end);

%% Colori
colori = lines(length(componenti));

%% FIGURA 1: Percentuale istantanea
figure;
hold on;
grid on;
box on;

for i = 1:length(componenti)

    j = componenti(i);

    plot(t(idx), percentuale(idx,j), ...
        'Color', colori(i,:), ...
        'LineWidth', 1.2, ...
        'DisplayName', sprintf('$\\tau_{regr,%d}$',j));

end

yline(50,'k--','50%', ...
    'HandleVisibility','off');

xlabel('Time [s]');
ylabel('Relative contribution [\%]','Interpreter','latex');

legend('Interpreter','latex', ...
    'Location','southoutside', ...
    'Orientation','horizontal');

xlim([t_start t_end]);
ylim([0 100]);

title('Instantaneous relative contribution', ...
    'Interpreter','latex');


%% FIGURA 2: Percentuale filtrata con media mobile
figure;
hold on;
grid on;
box on;

for i = 1:length(componenti)

    j = componenti(i);

    plot(t(idx), percentuale_media(idx,j), ...
        'Color', colori(i,:), ...
        'LineWidth', 1.8, ...
        'DisplayName', sprintf('$\\tau_{regr,%d}$',j));

end

yline(50,'k--','50%', ...
    'HandleVisibility','off');

xlabel('Time [s]');
ylabel('Relative contribution [\%]','Interpreter','latex');

legend('Interpreter','latex', ...
    'Location','southoutside', ...
    'Orientation','horizontal');

xlim([t_start t_end]);
ylim([0 100]);

title('Moving-average relative contribution (0.5 s window)', ...
    'Interpreter','latex');
