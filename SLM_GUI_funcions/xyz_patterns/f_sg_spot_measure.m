function measure = f_sg_spot_measure(app)
% The EI Method dropdown (XYZ patterns tab) as a spot measure: 'incoherent' (Incoherent (split by I_targ): a formula,
% f_sg_incoherent_light), 'disk' (Disk, f_sg_simulate_intensity) or 'field' (Centre field, f_sg_pwo_model). Estimate
% intensity and the optimizers use it (Incoherent can't see interference: Basic then measures by Disk, Phases + weights
% by Centre field, each said). No dropdown or any other value is an error, not a silent Disk (12-29).
if ~isprop(app, 'EIMethodDropDown')
    error('The app has no EI Method dropdown (EIMethodDropDown): check its name in App Designer');
end
val = app.EIMethodDropDown.Value;
names = {'Incoherent (split by I_targ)', 'Disk', 'Centre field'};
keys = {'incoherent', 'disk', 'field'};
k = find(strcmp(val, names));                                % an empty dropdown's Value is {}: no match
if ~ischar(val) || isempty(k)
    error('EI Method dropdown: no valid choice (Incoherent (split by I_targ), Disk or Centre field): check its Items');
end
measure = keys{k};
end
