function e = pseudo_noise(n, seed)
% Tekrarlanabilir, yaklasik standart normal sozde rasgele sayilar uretir.
%
% Testlerin Octave/MATLAB rasgele sayi uretecinin durumundan bagimsiz ve
% her calistirmada ayni sonucu vermesi icin basit bir dogrusal eslesik
% uretec (LCG) ve Box-Muller donusumu kullanilir.
    if nargin < 2
        seed = 12345;
    end
    m = 2^31;
    a = 1103515245;
    c = 12345;

    toplam = 2 * ceil(n / 2);
    u = zeros(toplam, 1);
    x = mod(seed, m);
    for i = 1:toplam
        x = mod(a * x + c, m);
        u(i) = (x + 0.5) / m;
    end

    u1 = u(1:2:end);
    u2 = u(2:2:end);
    r = sqrt(-2 * log(u1));
    z = [r .* cos(2 * pi * u2), r .* sin(2 * pi * u2)]';
    e = z(:);
    e = e(1:n);
end
