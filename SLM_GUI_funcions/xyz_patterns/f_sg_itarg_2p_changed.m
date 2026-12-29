function f_sg_itarg_2p_changed(app)
% The I_targ = I^2 (2P) box changed (its ValueChangedFcn; 12-29, replaces pressing Update W_est): I_targ now means the
% other unit, so rows on the rule (W_est = sqrt of the old I_targ1P) get the new rule's W, theta 0; rows whose W was
% optimized or typed keep it (said: optimize again for the new targets); beam-dump rows keep their W, their I_targ
% (W^2, W^4) shown in the new unit.
tab = app.UIImagePhaseTable.Data;
if isempty(tab)
    return
end
is_2p = logical(app.I_targI22PCheckBox.Value);
I = tab.I_targ;
old_rule = sqrt(I .^ (1 / (1 + ~is_2p)));                    % before the change: I_targ1P = sqrt(I) when it was 2P
new_rule = sqrt(I .^ (1 / (1 + is_2p)));
dump = f_sg_is_dump(tab, f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value));
on_rule = abs(tab.W_est - old_rule) <= 1e-9 * max(1, old_rule) & ~dump;
tab.W_est(on_rule) = new_rule(on_rule);
tab.I_targ(dump) = tab.W_est(dump) .^ (2 * (1 + is_2p));   % dump rows: W kept, I_targ = the light it takes, new unit
if ismember('theta', tab.Properties.VariableNames)
    tab.theta(on_rule) = 0;
end
app.UIImagePhaseTable.Data = tab;
n_kept = sum(~on_rule & ~dump);
fprintf('I_targ 2P %d: %d row(s) W_est from the rule', is_2p, sum(on_rule));
if n_kept
    fprintf('; %d optimized / typed row(s) kept: optimize again (or Set I_targ = 1)', n_kept);
end
fprintf('\n');
f_sg_auto_estimate(app);
end
