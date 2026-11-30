function v = f_sg_um_to_slm_units(reg1, v_um)
% a length in um (as the XYZ table: um from the FOV size at calibration) -> SLM units (post-affine, the target grid),
% by the scale of the region's XYZ affine (as the points are converted); 1 with no XYZ calibration (identity)
s = 1;
if isfield(reg1, 'xyz_affine_tf_mat') && ~isempty(reg1.xyz_affine_tf_mat)
    s = sqrt(abs(det(reg1.xyz_affine_tf_mat(1:2,1:2))));      % ~0.63 25X Right (940), ~0.49 25X Left (1064)
end
v = v_um * s;
end
