function korelogram_ciz(lags, degerler, guven_siniri, baslik, renk)
% ACF/PACF çubuk grafiğini %95 güven sınırlarıyla birlikte çizer.

stem(lags, degerler, 'filled', 'MarkerFaceColor', renk);
hold on;
plot(lags,  guven_siniri * ones(size(lags)), 'r--', 'LineWidth', 1.2);
plot(lags, -guven_siniri * ones(size(lags)), 'r--', 'LineWidth', 1.2);
title(baslik);
xlabel('Gecikme (Lag)');
ylabel('Korelasyon');
grid on;
hold off;
end
