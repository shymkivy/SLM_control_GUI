function f_sg_pat_add(app)

idx1 = strcmpi(app.GroupnameEditField.Value, {app.xyz_patterns.pat_name});

if ~sum(idx1)
    pat1.pat_name = app.GroupnameEditField.Value;
    pat1.xyz_pts = app.UIImagePhaseTable.Data;
    pat1.SLM_region = app.CurrentregionDropDown.Value;

    % the other groups' extra fields (e.g. groups_data from the pattern editor's Save groups), empty, same order:
    % struct arrays only concatenate with identical fields
    if isstruct(app.xyz_patterns) && ~isempty(fieldnames(app.xyz_patterns))
        fn = fieldnames(app.xyz_patterns);
        for n_f = 1:numel(fn)
            if ~isfield(pat1, fn{n_f}); pat1.(fn{n_f}) = []; end
        end
        pat1 = orderfields(pat1, fn);
    end

    app.xyz_patterns = [app.xyz_patterns, pat1];
    
    app.PatterngroupDropDown.Items = {app.xyz_patterns.pat_name};
    app.PatterngroupDropDown.Value = pat1.pat_name;
    app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
    app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];
    f_sg_state_autosave(app);
else
    disp('Pattern add failed, make a unique name');
end

end