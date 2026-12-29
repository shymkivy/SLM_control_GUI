function in = f_sg_pwo_inputs(app, mode, all_pat)
% What every point-weight optimizer works on (MATLAB_XYZ_SYNC_PLAN.md R3; Python: the XYZ panel's optimizer inputs):
% the XYZ table (a theta column added if missing), the current region, and the rows in scope: within, the groups
% all_pat (empty / missing: the selected rows' groups, else every group); across, every row. For those rows: Pattern,
% X / Y / Z (table units), I_targ1P (the I_targ 2P box applied), W_est, theta and the beam-dump rows (f_sg_is_dump).
if ~any(strcmp(mode, {'within', 'across'}))
    error('f_sg_pwo_inputs: mode ''%s'': within or across', mode);
end
tab = app.UIImagePhaseTable.Data;
if ~ismember('theta', tab.Properties.VariableNames)
    tab.theta = zeros(height(tab), 1);
end
in.mode = mode;
in.tab = tab;
in.reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
use = true(height(tab), 1);
if strcmp(mode, 'within')
    if ~exist('all_pat', 'var') || isempty(all_pat)
        if ~isempty(app.UIImagePhaseTableSelection)
            all_pat = unique(tab.Pattern(app.UIImagePhaseTableSelection(:, 1)));
        else
            all_pat = unique(tab.Pattern);
        end
    end
    use = ismember(tab.Pattern, all_pat);
end
in.rows = find(use);
in.groups = tab.Pattern(in.rows);
in.xyzp = [tab.X(in.rows), tab.Y(in.rows), tab.Z(in.rows)];
in.I1 = tab.I_targ(in.rows);
if app.I_targI22PCheckBox.Value
    in.I1 = sqrt(in.I1);
end
in.W0 = tab.W_est(in.rows);
in.theta0 = tab.theta(in.rows);
in.dump = f_sg_is_dump(tab(in.rows, :), in.reg1);
end
