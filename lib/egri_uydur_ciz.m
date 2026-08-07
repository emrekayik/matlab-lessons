function [beta, MSE] = egri_uydur_ciz(model, pbas, X, Y, xe, renk)
% @(p, x) biçimindeki bir modeli lsqcurvefit ile uydurur, xe üzerinde çizer.
% xe boş verilirse çizim yapılmaz (çok değişkenli modeller için).

beta = lsqcurvefit(model, pbas, X, Y);
if nargin >= 5 && ~isempty(xe)
    plot(xe, model(beta, xe), renk, 'linewidth', 2);
end
MSE = mean((Y - model(beta, X)).^2);
end
