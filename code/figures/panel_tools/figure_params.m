function Q = figure_params()
% figure_params - shared plotting and statistics settings for all figures.
Q.nboot_plot = 1000;    % bootstrap samples behind every plotted error bar / band
Q.nboot_test = 10000;   % bootstrap samples for every pairwise significance test
                        % (enough to resolve p-values below 0.001)
Q.randseed = 1;         % random seed for the hierarchical bootstrap (boot_invar, fig5_adaptation)
Q.ci_plot = 1 - diff(normcdf([-1 1]));  % tail mass for the central 68.27% interval (= +/-1 SD if Gaussian)
Q.cc_floor = 0.01;      % CC floor for forming IC/CC ratios (Methods)
Q.font = 'Arial'; Q.fontsize = 8;
% group greys for participant dots (consistent across all figures)
Q.gray_speech  = [0.10 0.10 0.10];   % speech-selective: black
Q.gray_all     = [0.30 0.30 0.30];   % all electrodes (Supp 4): dark grey
Q.gray_matched = [0.45 0.45 0.45];   % matched non-selective groups: medium grey
Q.gray_nonsel  = [0.72 0.72 0.72];   % non-selective: light grey
Q.dot_alpha = 0.8;      % participant-dot opacity (high enough that the group greys stay distinct)
Q.cap_shared = 1.2;     % shared y-axis top for related panels (Fig 2D-F, 3C-D, Supp 8B); values above -> labelled triangle
Q.w_ref = [0.01 2.5];   % participant-weight range (summed CC) for the dot-size scale (clipped outside)
Q.area_ref = [10 110];  % marker area (pt^2) at the ends of w_ref; area ~ sqrt(weight)
Q.dot_face = [1 1 1]; Q.dot_edge = [0.35 0.35 0.35]; Q.dot_size = 14; Q.dot_jitter = 0.18;
end
