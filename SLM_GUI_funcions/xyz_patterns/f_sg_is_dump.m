function is_dump = f_sg_is_dump(tab_data, reg1)
% Beam-dump rows of an XYZ table: at the region's beam_dump_xy with Z = 0 (Basic's rule, MATLAB_XYZ_SYNC_PLAN.md R2:
% one place instead of an inline test per optimizer / Estimate).
bd = reg1.beam_dump_xy;
is_dump = tab_data.X == bd(1) & tab_data.Y == bd(2) & tab_data.Z == 0;
end
