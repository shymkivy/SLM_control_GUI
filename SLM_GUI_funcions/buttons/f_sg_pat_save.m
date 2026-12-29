function f_sg_pat_save(app)

idx1 = strcmpi(app.PatterngroupDropDown.Value, {app.xyz_patterns.pat_name});

% a new name must not be another group's (as Add group): duplicates break every lookup by name (scan, selection)
new_name = app.GroupnameEditField.Value;
if any(strcmpi(new_name, {app.xyz_patterns(~idx1).pat_name}))
    fprintf('Group name ''%s'' already exists: pick a unique name (Save group not done)\n', new_name);
    return
end

if sum(idx1)
    app.xyz_patterns(idx1).pat_name = new_name;
    app.xyz_patterns(idx1).xyz_pts = app.UIImagePhaseTable.Data;
    app.xyz_patterns(idx1).SLM_region = app.CurrentregionDropDown.Value;

    f_sg_pat_update(app, find(idx1));
    
    app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
    app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];
    if isfield(app.SLM_ops, 'state_ready') && ismember(lower(new_name), app.SLM_ops.ops_keys.pattern)   % yours, not startup's
        fprintf('Save group: ''%s'' is defined in the ops files: this change lasts until the GUI closes (save it under a new name, or change f_SLM_local_ops.m, to keep it)\n', new_name);
    end
    f_sg_state_autosave(app);
else
    disp('Pattern save failed')
end

end