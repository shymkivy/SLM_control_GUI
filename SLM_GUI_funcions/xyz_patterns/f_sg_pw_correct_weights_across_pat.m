function f_sg_pw_correct_weights_across_pat(app)
% Optimize across (the old button; now Optimize + Scope, f_sg_pwo_optimize): every spot of every group at one level (the most demanding spot's), each group's
% excess to a beam-dump row at the region's beam dump (Idx 999, Z 0; the old ones replaced), by the chosen
% point-weight optimizer. One path for Basic and Phases + weights: f_sg_pwo_table (MATLAB_XYZ_SYNC_PLAN.md R3, 12-29).
f_sg_pwo_table(app, 'across');
end
