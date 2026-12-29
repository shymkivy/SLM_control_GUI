function region_list = f_sg_regions_for_slm(app, region_list)
% the regions of region_list the SLM in use uses (its SLM_params regions_use; empty = all)
% used at startup / SLM switch (f_sg_load_region_list) and by the saved-state load (f_sg_state_load)

regions_use = app.SLM_ops.SLM_params_use.regions_use;
if ~isempty(regions_use)
    is_reg = false(numel(region_list),1);
    for n_reg = 1:numel(region_list)
        is_reg(n_reg) = any(strcmpi(region_list(n_reg).reg_name, regions_use));
    end
    region_list(~is_reg) = [];
end

end
