function run_all()
%RUN_ALL Execute the full HTGR-model verification suite against the thesis
%   results and write plots to out/. Usage:
%     >> addpath('src'); test.run_all
%   or headless:
%     matlab -batch "addpath('src'); test.run_all"

tstart = tic;
suites = {@test.test_steady_state, @test.test_eigenvalues, ...
          @test.test_transients, @test.test_case_A};
results = cell(1, numel(suites));
for k = 1:numel(suites)
    results{k} = suites{k}();
end

fprintf('\n==================== SUMMARY ====================\n');
nfail = 0;
lines = {};
for k = 1:numel(results)
    r = results{k};
    fprintf('%-15s %3d checks, %3d pass, %3d fail\n', r.name, r.n, r.pass, r.fail);
    lines{end+1} = sprintf('%-15s %3d checks, %3d pass, %3d fail', ...
        r.name, r.n, r.pass, r.fail); %#ok<AGROW>
    for j = 1:numel(r.failures)
        fprintf('    FAIL: %s\n', r.failures{j});
        lines{end+1} = sprintf('    FAIL: %s', r.failures{j}); %#ok<AGROW>
    end
    nfail = nfail + r.fail;
end
fprintf('elapsed %.1f s; plots in %s\n', toc(tstart), test.util.outDir());

fid = fopen(fullfile(test.util.outDir(), 'summary.txt'), 'w');
fprintf(fid, '%s\n', lines{:});
fclose(fid);

if nfail > 0
    error('run_all:failures', '%d check(s) failed.', nfail);
end
fprintf('ALL CHECKS PASSED.\n');
end
