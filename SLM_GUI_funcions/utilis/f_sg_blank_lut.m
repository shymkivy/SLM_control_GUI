function blank_lut = f_sg_blank_lut(app)
% the blank SLM image (gray levels): 0, or with a WFC the WFC as measured (flat SLM at the WFC's wavelength),
% as Meadowlark's solid + WFC. Used by the blank pointer and Blank display

if isfield(app.SLM_ops, 'WFC_full') && ~isempty(app.SLM_ops.WFC_full)
    blank_lut = app.SLM_ops.WFC_full;
else
    blank_lut = uint8(app.SLM_blank_phase);
end

end
