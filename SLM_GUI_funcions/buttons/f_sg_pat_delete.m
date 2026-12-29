function f_sg_pat_delete(app)

idx1 = strcmpi(app.PatterngroupDropDown.Value, {app.xyz_patterns.pat_name});

if sum(idx1)
    if numel(idx1)>1
        if ismember(lower(app.xyz_patterns(idx1).pat_name), app.SLM_ops.ops_keys.pattern)
            fprintf('Delete group: ''%s'' is defined in the ops files: it comes back at the next start (remove it from f_SLM_local_ops.m to drop it)\n', ...
                    app.xyz_patterns(idx1).pat_name);
        end
        app.xyz_patterns(idx1) = [];
        app.PatterngroupDropDown.Items(idx1) = [];
        app.PatternDropDownCtr.Items = [{'None'}, app.xyz_patterns.pat_name];
        app.PatternDropDownAI.Items = [{'None'}, app.xyz_patterns.pat_name];
    else
        disp('Need to keep at least one')
    end
    f_sg_pat_update(app)
    f_sg_state_autosave(app);
else
    disp('Pattern delete failed')
end

end