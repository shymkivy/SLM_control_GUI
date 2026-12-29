function f_sg_pat_update(app, manual_pattern_input)

if exist('manual_pattern_input', 'var')
    current_pat = manual_pattern_input;
else
    current_pat = find(strcmpi(app.PatterngroupDropDown.Value, {app.xyz_patterns.pat_name}));
end

% a group whose region the current SLM doesn't use (regions_use) can't be shown: its region is not
% in the Current region list. Stay on the shown group (UserData), else the first usable one
reg_names = {app.region_list.reg_name};
usable = false(1, numel(app.xyz_patterns));
for n_pat = 1:numel(app.xyz_patterns)
    usable(n_pat) = any(strcmpi(app.xyz_patterns(n_pat).SLM_region, reg_names));
end
if ~usable(current_pat)
    fprintf('Pattern group ''%s'' is for region ''%s'', which %s does not use (%s)\n', app.xyz_patterns(current_pat).pat_name, ...
        app.xyz_patterns(current_pat).SLM_region, app.SLMtypeDropDown.Value, strjoin(reg_names, ', '));
    shown = find(strcmpi(app.PatterngroupDropDown.UserData, {app.xyz_patterns.pat_name}) & usable, 1);
    if isempty(shown); shown = find(usable, 1); end
    if isempty(shown)
        app.PatterngroupDropDown.Items = {app.xyz_patterns.pat_name};
        fprintf('No pattern group is for a region %s uses; make one in that region\n', app.SLMtypeDropDown.Value);
        return
    end
    current_pat = shown;
    fprintf('Showing ''%s''\n', app.xyz_patterns(current_pat).pat_name);
end

pat1 = app.xyz_patterns(current_pat);

app.PatterngroupDropDown.Items = {app.xyz_patterns.pat_name};
app.PatterngroupDropDown.Value = pat1.pat_name;
app.PatterngroupDropDown.UserData = pat1.pat_name;      % the group shown
app.GroupnameEditField.Value = pat1.pat_name;
app.CurrentregionDropDown.Items = {app.region_list.reg_name};
app.CurrentregionDropDown.Value = pat1.SLM_region;
app.UIImagePhaseTable.Data = dump_targets(app, pat1);
f_sg_auto_estimate(app);                                     % Auto (Estimate): I_est for the group shown


end

function tab = dump_targets(app, pat1)
% the group's beam-dump rows show I_targ = the light they take (W^2, W^4 with the I_targ 2P box; 12-29, F4): groups
% saved before kept 0 / 1 there. The shown table only (the group changes at Save group). A region without params
% for this SLM / objective: shown as saved (uploads say what is missing).
tab = pat1.xyz_pts;
if isempty(tab) || ~all(ismember({'Idx', 'W_est', 'I_targ'}, tab.Properties.VariableNames))
    return
end
try
    reg1 = f_sg_get_reg_deets(app, pat1.SLM_region);
catch
    return
end
is_2p = app.I_targI22PCheckBox.Value;
is_2p = ~isempty(is_2p) && logical(is_2p);
d = f_sg_is_dump(tab, reg1);
tab.I_targ(d) = tab.W_est(d) .^ (2 * (1 + is_2p));
end
