function [t, SE] = katsayi_t_testi(X, Btah, MSE)
% En küçük kareler katsayılarının standart hataları ve t istatistikleri.
%
% X : tasarım matrisi (ilk sütunu sabit terim için birler)

A = inv(X' * X);
SE = sqrt(MSE * diag(A));
t = Btah(:) ./ SE;
end
