function c = f_sg_AO_drop_im_sm2(c)
% saved AO run data without the 5x upsampled bead images (im_sm2, 401x401 per frame, ~90% of a run
% file): rebuild exactly with interp2 of im_sm as f_get_PFS_deets_fast; im, im_sm and all numbers kept
% c: cell of struct arrays (deeps_post, mode_data_all); entries without im_sm2 are left as they are

for k = 1:numel(c)
    if isstruct(c{k}) && isfield(c{k}, 'im_sm2')
        c{k} = rmfield(c{k}, 'im_sm2');
    end
end

end
