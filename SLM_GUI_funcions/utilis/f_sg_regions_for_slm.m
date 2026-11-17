function region_list = f_sg_regions_for_slm(app, region_list)
% the regions of region_list the current SLM uses (SLM_params regions_use; empty = all)
% used at startup / SLM switch (f_sg_load_region_list) and by Load ops

ops = app.SLM_ops;
if isfield(ops, 'regions_use')
    if ~isempty(ops.regions_use)
        is_reg = false(numel(region_list),1);
        for n_reg = 1:numel(region_list)
            is_reg(n_reg) = sum(strcmpi(region_list(n_reg).reg_name, ops.regions_use));
        end
        region_list(~is_reg) = [];
    end
end

end
