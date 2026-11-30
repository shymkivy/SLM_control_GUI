function coord_corr = f_sg_xyz_coord_to_slm(reg1, coord, compensate_z)
% table point (um) -> SLM units, one order for uploads, scans, View and AO runs:
% 1) z compensation (AO file's defocus fit, evaluated at the table z it was measured at) when compensate_z,
% 2) the XYZ affine (f_sg_coord_correct). Exact (0,0,0) points (zero order) stay untouched by both.
if compensate_z
    zero_pt = all(coord.xyzp == 0, 2);
    coord_c = f_sg_AO_coord_compensate_z(coord, reg1);
    coord_c.xyzp(zero_pt, :) = 0;
    coord = coord_c;
end
coord_corr = f_sg_coord_correct(reg1, coord);
end
