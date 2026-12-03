function stats_save(fig, tests)
% stats_save - save a figure's array of boot_test/other result structs.
D = pkg_dirs();
f = mkpdir([D.stats '/tests_' fig '.mat']);
save(f, 'tests');
end
