function assert_error(fh, message)
% Verilen fonksiyonun hata firlattigini dogrular.
    if nargin < 2
        message = 'hata bekleniyordu ancak fonksiyon basariyla tamamlandi';
    end
    raised = false;
    try
        fh();
    catch
        raised = true;
    end
    if ~raised
        error('assert_error: %s', message);
    end
end
