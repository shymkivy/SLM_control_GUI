function rp = f_sg_new_reg_params(ops, SLM_name, obj_name, reg_name)
% A complete region-params entry for a combination that has none yet (layer 1, computed defaults):
% template + key fields; phase and beam diameter = the region's height in pixels on this SLM (as the
% saved params: 1152 for the BNS1920 halves and Full SLM); corrections none. Not saved by itself: the
% region editor shows it, Save region stores it.
% ops: app.SLM_ops (SLM_params, region_list = the stores).

t = f_sg_default_templates();
rp = t.region_params;
rp.SLM_name = SLM_name;
rp.obj_name = obj_name;
rp.reg_name = reg_name;

slm = ops.SLM_params(strcmpi({ops.SLM_params.SLM_name}, SLM_name));
reg = ops.region_list(strcmpi({ops.region_list.reg_name}, reg_name));
if isempty(slm) || isempty(reg)
    error('New region params: unknown SLM ''%s'' or region ''%s''', SLM_name, reg_name);
end
reg_px = round(diff(reg(1).height_range)*slm(1).height);
rp.phase_diameter = reg_px;
rp.beam_diameter = reg_px;

end
