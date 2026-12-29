function f_sg_pwo_optimize(app)
% Optimize (button OptimizeButton; 12-29, replaced Optimize W_est within / across pat, as the Python GUI): the chosen
% Optimizer (OptimizerDropDown) on the Scope (ScopeDropDown): 'Within patterns' = every group on its own, 'Within
% selected patterns' = the groups of the selected rows, 'Across patterns' = one level for all + dump rows.
% One path: f_sg_pwo_table.
if ~isprop(app, 'ScopeDropDown')
    error('Optimize: the app has no Scope dropdown (ScopeDropDown): check its name in App Designer');
end
switch app.ScopeDropDown.Value
    case 'Within patterns'
        tab = app.UIImagePhaseTable.Data;
        if isempty(tab)
            disp('Optimize: the XYZ table is empty');
            return
        end
        f_sg_pwo_table(app, 'within', unique(tab.Pattern));
    case 'Within selected patterns'
        sel = app.UIImagePhaseTableSelection;
        if isempty(sel)
            disp('Optimize (within selected patterns): select a row of each pattern to optimize');
            return
        end
        f_sg_pwo_table(app, 'within', unique(app.UIImagePhaseTable.Data.Pattern(sel(:, 1))));
    case 'Across patterns'
        f_sg_pwo_table(app, 'across');
    otherwise
        error('Scope dropdown: ''%s'' is not a scope (check its Items)', char(string(app.ScopeDropDown.Value)));
end
end
