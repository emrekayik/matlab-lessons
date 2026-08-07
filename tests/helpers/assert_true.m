function assert_true(condition, message)
% Verilen kosul dogru degilse hata firlatir.
    if nargin < 2
        message = 'kosul saglanmadi';
    end
    if ~(isscalar(condition) && islogical(logical(condition)) && all(condition))
        error('assert_true: %s', message);
    end
end
