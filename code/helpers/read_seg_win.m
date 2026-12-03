function seg_win = read_seg_win(alignment_point)

switch alignment_point
	case 'onset'
		seg_win = [-0.5, 1.5];
	case 'offset'
		seg_win = [-1.5, 0.5];
	otherwise
		error('Switch fell through');
end