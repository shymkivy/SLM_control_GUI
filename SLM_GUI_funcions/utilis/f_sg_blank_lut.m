function blank_lut = f_sg_blank_lut(app)
% the blank SLM image (gray levels): all 0, the off level (12-31, master). 11-17 to 12-31 it was the WFC when the
% SLM had one (a flat mirror); for a mirror upload XYZ coord 0,0 (WFC + LUT correction). Used by the blank
% pointer and Blank display

blank_lut = uint8(app.SLM_blank_phase);

end
