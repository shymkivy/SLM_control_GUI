function f_sg_tab_val_changed(app, event)

% to prevent repeating index
tab_data = app.UIImagePhaseTable.Data;
if strcmpi(tab_data.Properties.VariableNames(event.Indices(2)), 'Idx')
    temp_idx = tab_data.Idx;
    temp_idx(event.Indices(1)) = [];
    current_data = event.NewData;
    is_taken = sum(temp_idx == current_data);
    while is_taken
        current_data = current_data + 1;
        is_taken = sum(temp_idx == current_data);
    end
    tab_data.Idx(event.Indices(1)) = current_data;
end
col = tab_data.Properties.VariableNames{event.Indices(2)};
% a moved spot: its optimized phase no longer applies (Phases + weights)
if any(strcmpi(col, {'X', 'Y', 'Z'})) && ismember('theta', tab_data.Properties.VariableNames)
    tab_data.theta(event.Indices(1)) = 0;
end
% I_targ typed: that row's W_est back on the rule sqrt(I_targ1P) (12-13: uploads / scans use W_est, f_sg_table_weights)
if strcmpi(tab_data.Properties.VariableNames(event.Indices(2)), 'I_targ')
    r = event.Indices(1);
    if ismember('theta', tab_data.Properties.VariableNames)
        tab_data.theta(r) = 0;                               % back on the rule: no optimized phase
    end
    if app.I_targI22PCheckBox.Value
        tab_data.W_est(r) = sqrt(sqrt(tab_data.I_targ(r)));
    else
        tab_data.W_est(r) = sqrt(tab_data.I_targ(r));
    end
end
% W_est typed: that row's I_targ by the rule backwards (W^2, W^4 with the I_targ 2P box), theta 0: the two always
% agree (12-29, as the Python GUI; was a one-way override). A dump row stays a dump (its I_targ = the light it takes).
if strcmpi(col, 'W_est')
    r = event.Indices(1);
    w = tab_data.W_est(r);
    if ~isfinite(w) || w < 0
        tab_data.W_est(r) = event.PreviousData;
        app.UIImagePhaseTable.Data = tab_data;
        warning('Row %d: W_est must be a number >= 0; kept %g', r, event.PreviousData);
        return
    end
    tab_data.I_targ(r) = w ^ (2 * (1 + logical(app.I_targI22PCheckBox.Value)));
    if ismember('theta', tab_data.Properties.VariableNames)
        tab_data.theta(r) = 0;
    end
end
app.UIImagePhaseTable.Data = tab_data;
f_sg_auto_estimate(app);                                     % Auto (Estimate): I_est for the edited table

end