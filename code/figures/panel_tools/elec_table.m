function T = elec_table(P, elec, group_label, varargin)
% elec_table - per-electrode Source Data rows: participant code, electrode
% ID, group, hemisphere, and every per-electrode quantity behind the figures.
% Repeated electrodes (matched sets drawn with replacement) appear once per
% draw, with a draw_count column.
I.extra = {}; I = parse_optInputs_keyvalue(varargin, I);
S = P.S; elec = elec(:);
[ue, ~, g] = unique(elec, 'stable'); cnt = accumarray(g, 1);
e = ue;
tw = P.t > 0 & P.t < P.t_lim;
T = table();
T.participant = reshape(S.all_subjid(S.subj_index(e)), [], 1);
T.electrode = reshape(S.elec_names(e), [], 1);
T.group = repmat({group_label}, numel(e), 1);
T.draw_count = cnt;
T.hemisphere = reshape(S.hemis(e), [], 1);
T.mean_CC_0_500ms = mean(P.CC(tw, e), 1)';
T.mean_IC_0_500ms = mean(P.IC(tw, e), 1)';
T.IC_CC_ratio = T.mean_IC_0_500ms ./ T.mean_CC_0_500ms;
T.IC_CC_ratio(T.mean_CC_0_500ms <= figure_params().cc_floor) = NaN;
T.speech_selectivity_index = reshape(P.selectivity(e), [], 1);
T.distance_to_TE11_mm = S.te11_dist(e);
T.response_latency_ms = P.delay_all(e) * 1000;
T.latency_reliable = P.delay_reliable(e);
T.integration_window_ms = P.int_win(e) * 1000;
for k = 1:2:numel(I.extra)
    T.(I.extra{k}) = I.extra{k+1}(e);
end
end
