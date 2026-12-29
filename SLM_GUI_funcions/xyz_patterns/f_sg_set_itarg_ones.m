function f_sg_set_itarg_ones(app)
% Set I_targ = 1 (button SetI_Targ1Button; replaced Update W_est 12-29, as Python): every spot the same target and no
% optimization: I_targ = 1 in every row, W_est from the rule (sqrt(I_targ1P) = 1), theta 0, the beam-dump rows
% (f_sg_is_dump) removed. The whole table; Save the pattern group to keep it (re-picking the group undoes it).
tab = app.UIImagePhaseTable.Data;
if isempty(tab)
    return
end
dump = f_sg_is_dump(tab, f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value));
tab(dump, :) = [];
tab.I_targ(:) = 1;
tab.W_est(:) = 1;
if ismember('theta', tab.Properties.VariableNames)
    tab.theta(:) = 0;
end
app.UIImagePhaseTable.Data = tab;
f_sg_auto_estimate(app);
fprintf('Set I_targ = 1: %d row(s), W_est from the rule, theta 0; %d beam-dump row(s) removed\n', height(tab), sum(dump));
end
