function [beta, MSE] = leasqr_uydur_ciz(model, pbas, X, Y, xe, renk)
% @(x, p) biçimindeki bir modeli leasqr ile uydurur, xe üzerinde çizer.

[~, beta] = leasqr(X, Y, pbas, model);
plot(xe, model(xe, beta), renk, 'linewidth', 2);
MSE = mean((Y - model(X, beta)).^2);
end
