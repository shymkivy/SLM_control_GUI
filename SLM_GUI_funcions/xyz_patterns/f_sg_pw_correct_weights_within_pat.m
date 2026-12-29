function f_sg_pw_correct_weights_within_pat(app, all_pat)
% Optimize within (the old button; now Optimize + Scope, f_sg_pwo_optimize): each pattern group of the selection (all_pat; default the selected rows'
% groups, else all) balanced on its own by the chosen point-weight optimizer, beam-dump rows held. One path for Basic
% and Phases + weights: f_sg_pwo_table (MATLAB_XYZ_SYNC_PLAN.md R3, 12-29).
if ~exist('all_pat', 'var')
    all_pat = [];
end
f_sg_pwo_table(app, 'within', all_pat);
end
