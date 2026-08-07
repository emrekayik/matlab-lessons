function assert_close(actual, expected, tol, message)
% Iki sayisal degerin (veya dizinin) verilen tolerans icinde esit oldugunu dogrular.
    if nargin < 3 || isempty(tol)
        tol = 1e-10;
    end
    if nargin < 4
        message = 'degerler beklenenden farkli';
    end
    if ~isequal(size(actual), size(expected))
        error('assert_close: %s (boyutlar farkli: [%s] ~= [%s])', ...
            message, num2str(size(actual)), num2str(size(expected)));
    end
    diff = abs(actual(:) - expected(:));
    if any(isnan(diff)) || any(diff > tol)
        error('assert_close: %s (en buyuk fark: %g, tolerans: %g)', ...
            message, max(diff), tol);
    end
end
