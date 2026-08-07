function [params, logL, AIC] = arima_uydur(y, p, q)
% ARMA(p,q) modelini koşullu en küçük kareler ile uydurur; logL ve AIC döndürür.

y = y(:);
N = length(y);
m = max(p, q);

param0 = [mean(y); zeros(p, 1); zeros(q, 1)];
options = optimset('MaxFunEvals', 3000 * length(param0), 'MaxIter', 3000, 'Display', 'off');

[opt_params, ~, exitflag] = fminsearch(@(par) arima_ssr(par, y, p, m), param0, options);

[c_opt, phi_opt, theta_opt] = parametreleri_ayir(opt_params, p);
residuals = arima_artiklari(y, c_opt, phi_opt, theta_opt);

N_eff = N - m;
sigma2_opt = sum(residuals(m+1:end).^2) / N_eff;
logL = -(N_eff / 2) * (log(2 * pi) + log(sigma2_opt) + 1);

k = 1 + p + q + 1;
AIC = -2 * logL + 2 * k;

params = struct('constant', c_opt, 'ar', phi_opt, 'ma', theta_opt, ...
    'variance', sigma2_opt, 'exitflag', exitflag);
end

function ssr = arima_ssr(par, y, p, m)
[c, phi, theta] = parametreleri_ayir(par, p);
eps = arima_artiklari(y, c, phi, theta);
ssr = sum(eps(m+1:end).^2);
if isnan(ssr) || isinf(ssr)
    ssr = 1e12;
end
end

function [c, phi, theta] = parametreleri_ayir(par, p)
c = par(1);
phi = par(2:p+1);
theta = par(p+2:end);
end
