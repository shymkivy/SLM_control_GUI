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
app.UIImagePhaseTable.Data = tab_data;

end