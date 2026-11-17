function win = f_sg_AO_crop_window(frames, m_idx, n_idx)
% bead window frames(m_idx, n_idx, :); the part outside the frame (bead near the edge) is filled
% with each frame's median (background), so the window keeps its size and centre
% (f_get_PFS_deets_fast needs a square window; the bead position update assumes it is centred)

[H, W, F] = size(frames);
in_m = m_idx >= 1 & m_idx <= H;
in_n = n_idx >= 1 & n_idx <= W;
win = zeros(numel(m_idx), numel(n_idx), F, 'like', frames);
for n_fr = 1:F
    fr = frames(:,:,n_fr);
    win(:,:,n_fr) = median(fr(:));
    win(in_m, in_n, n_fr) = fr(m_idx(in_m), n_idx(in_n));
end

end
