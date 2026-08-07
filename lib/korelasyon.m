function r = korelasyon(x, y)
% İki değişken arasındaki Pearson korelasyon katsayısı.

x = x(:);
y = y(:);
sxy = sum((x - mean(x)) .* (y - mean(y)));
sx  = sqrt(sum((x - mean(x)).^2));
sy  = sqrt(sum((y - mean(y)).^2));
r = sxy / (sx * sy);
end
