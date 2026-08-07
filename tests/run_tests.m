function failures = run_tests()
% Depodaki tum birim testleri calistirir.
%
% Kullanim:
%   octave --no-gui --eval "run_tests"        (tests/ dizini icinden)
%
% Her test dosyasi tests/test_*.m adinda olmali ve {ad, fonksiyon_kolu}
% ciftlerinden olusan bir hucre dizisi dondurmelidir.

    tests_dir = fileparts(mfilename('fullpath'));
    repo_root = fileparts(tests_dir);

    addpath(fullfile(tests_dir, 'helpers'));
    addpath(fullfile(repo_root, 'final'));
    addpath(fullfile(repo_root, 'hafta7'));

    if exist('pkg', 'builtin') || exist('pkg', 'file')
        try
            pkg load statistics;
        catch
            % istatistik paketi yoksa ona ihtiyac duyan testler atlanir
        end
    end

    files = dir(fullfile(tests_dir, 'test_*.m'));
    passed = 0;
    failures = {};

    for f = 1:numel(files)
        [~, suite_name] = fileparts(files(f).name);
        fprintf('\n%s\n', suite_name);

        cases = feval(suite_name);
        for c = 1:size(cases, 1)
            case_name = cases{c, 1};
            case_fh = cases{c, 2};
            try
                case_fh();
                passed = passed + 1;
                fprintf('  ok    %s\n', case_name);
            catch err
                failures{end+1, 1} = sprintf('%s / %s', suite_name, case_name);
                failures{end, 2} = err.message;
                fprintf('  FAIL  %s\n          %s\n', case_name, err.message);
            end
        end
    end

    total = passed + size(failures, 1);
    fprintf('\n----------------------------------------\n');
    fprintf('%d test calistirildi, %d basarili, %d basarisiz\n', ...
        total, passed, size(failures, 1));

    if ~isempty(failures)
        exit(1);
    end
end
