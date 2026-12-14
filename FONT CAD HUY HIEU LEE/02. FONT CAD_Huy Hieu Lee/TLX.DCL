////// Update 11/03/97


dcl_settings : default_dcl_settings { audit_level = 0; }

edtext : dialog {
label = "Edit Text";
initial_focus = "n_stri";
fixed_width = true;
spacer;
: edit_box {
	label = "Text: ";
	mnemonic = "T";
	key = "n_stri";
	width = 50;
	edit_limit = 255;
	allow_accept = true;
}
:row {
	:column {
	: edit_box {
		label = "Height:";
		mnemonic = "H";
		key = "height";
		edit_width = 10;
		allow_accept = true;
	}
	: edit_box {
		label = "Rotation:";
		mnemonic = "R";
		key = "alp";
		edit_width = 10;
		allow_accept = true;
	}
	}
	: column {
	: popup_list {
		label = "Style:";
		mnemonic = "S";
		key = "kieu";
		edit_width = 18;
	}
	: toggle  {
		label = "Invert    ";
		mnemonic = "I";
		key = "cvtv";
	}
	}
}
spacer;
ok_cancel;
errtile;
}

ddset : dialog {
 label= "Select the Project and its Item";
 spacer;
 : column {
	fixed_width = true;
	: popup_list {
		label = "Project:";
		mnemonic = "P";
		key = "project";
		edit_width = 40;
	}
	: popup_list {
		label = "Item:";
		mnemonic = "I";
		key = "items";
		edit_width = 40;
	}
	: popup_list {
		label = "Chu nhiem de an:";
		mnemonic = "C";
		key = "person";
		edit_width = 30;
	}
	: edit_box {
		label = "Nguoi kiem tra: ";
		mnemonic = "N";
		key = "person2";
	}
	: edit_box {
		label = "Thiet ke chinh: ";
		mnemonic = "T";
		key = "person3";
	}
	: edit_box {
		label = "Thiet ke :";
		mnemonic = "k";
		key = "person4";
	}
	: edit_box {
		label = "Nguoi ve :";
		mnemonic = "o";
		key = "person5";
	}
	: edit_box {
		label = "So hieu ban ve :";
		mnemonic = "S";
		key = "sohieu";
	}
	: edit_box {
		label = "Ten Viet:";
		mnemonic = "V";
		key = "ten_vnm";
	}
	: edit_box {
		label = "Ten Anh :";
		mnemonic = "A";
		key = "ten_elh";
	}
	: edit_box {
		label = "Ten file luu :";
		mnemonic = "f";
		key = "luufile";
	}
 }
 spacer;
 ok_cancel;
 errtile;
}

ddmbtt : dialog {
label = "Tinh va ve san nen";
: row {
	: button {
		label = "File...";
		key = "chonfile";
		mnemonic = "F";
		width = 10;
	}
	: edit_box {
		key = "gofile";
		width = 37;
	}
}
:boxed_column {
    :row {
	:column {
	: edit_box {
		label = "He so xop :";
		mnemonic = "H";
		key = "heso";
	}
	: edit_box {
		label = "Ti le 1/x :";
		mnemonic = "T";
		key = "tile";
		edit_width = 10;
	}
	: edit_box {
		label = "R ghi kldd:";
		mnemonic = "R";
		key = "bankinh";
	}
	}
	: column {
	: edit_box {
		label = "So o ngang  :";
		mnemonic = "S";
		key = "sooo";
	}
	: edit_box {
		label = "Cao chu kldd:";
		mnemonic = "C";
		key = "cckl";
	}
	: edit_box {
		label = "Cao chu cot :";
		mnemonic = "a";
		key = "ccot";
	}
	}
    }
    : edit_box {
	label = "Khoang cach den dimension...........:";
	mnemonic = "K";
	key = "kcach";
    }
}
spacer;
ok_cancel;
errtile;
}

ddlead : dialog {
label = "Text for Leader";
initial_focus = "viet";
: edit_box {
	label = "Tieng Viet:";
	mnemonic = "V";
	key = "viet";
	edit_width = 30;
}
: edit_box {
	label = "Tieng Anh :";
	mnemonic = "A";
	key = "anh";
}
spacer;
ok_cancel;
errtile;
}

ddtam : dialog {
label = "Mat cat Ong, Muong";
initial_focus = "gofile";
: row {
	: button {
		label = "File...";
		key = "chonfile";
		mnemonic = "F";
		width = 10;
	}
	: edit_box {
		key = "gofile";
		width = 43;
	}
}
: boxed_column {
	label = "Mot so tuy chon";
	: row {
	: column {
		: radio_button {
			label = "Ong cap";
			mnemonic = "O";
			key = "ocap";
		}
		: radio_button {
			label = "Ong thoat";
			mnemonic = "t";
			key = "othoat";
		}
		: radio_button {
			label = "Muong";
			mnemonic = "M";
			key = "muong";
		}
	}
	: column {
		: edit_box {
			label = "Ti le 1/X";
			mnemonic = "X";
			key = "xtile";
		}
		: edit_box {
			label = "Ti le 1/Y";
			mnemonic = "Y";
			key = "ytile";
		}
	}
	: column {
		: toggle  {
			label = "Khung ben";
			mnemonic = "K";
			key = "khung";
		}
		: edit_box {
			label = "Cot SS";
			mnemonic = "C";
			key = "caodo";
		}
	}
	}
	: edit_box {
		label = "Kh.cach tu diem bat dau den cot 0.0 (cm)";
		key = "kcach1";
	}
	: edit_box {
		label = "Kh.cach tu day ong/muong den day ho (mm)";
		key = "kcach2";
	}
	: edit_box {
		label = "Khoang cach tu mat dat den tam dan (mm) ";
		key = "kcach3";
	}
	: edit_box {
		label = "Ten Anh ";
		mnemonic = "A";
		key = "aten";
	}
	: edit_box {
		label = "Ten Viet";
		mnemonic = "V";
		key = "vten";
	}
}
ok_cancel;
errtile;
}

ddgio : dialog {
 label= "Toc do gio theo 8 huong";
 initial_focus = "bac";
 : row {
    : column {
	: edit_box {
		label = "Bac.....";
		key = "bac";
		edit_width = 10;
	}
	: edit_box {
		label = "Dong Bac";
		key = "d_bac";
	}
	: edit_box {
		label = "Dong....";
		key = "dong";
	}
	: edit_box {
		label = "Dong Nam";
		key = "d_nam";
	}
    }
    : column {
	: edit_box {
		label = "Nam....";
		key = "nam";
		edit_width = 10;
	}
	: edit_box {
		label = "Tay Nam";
		key = "t_nam";
	}
	: edit_box {
		label = "Tay....";
		key = "tay";
	}
	: edit_box {
		label = "Tay Bac";
		key = "t_bac";
	}
    }
 }
 ok_cancel;
}

ddwglist : dialog {
label = "Liet ke ban ve & cac ban liet ke";
initial_focus = "gofile";
: row {
	: button {
		label = "File...";
		key = "chonfile";
		mnemonic = "F";
		width = 10;
	}
	: edit_box {
		key = "gofile";
		width = 37;
	}
}
:boxed_column {
    :row {
	:column {
	: edit_box {
		label = "InterLine: ";
		mnemonic = "L";
		key = "intlin";
	}
	: edit_box {
		label = "Starting Y:";
		mnemonic = "S";
		key = "yyyy";
	}
	}
	: column {
	: edit_box {
		label = "InterParagrap: ";
		mnemonic = "P";
		key = "intpara";
	}
	: edit_box {
		label = "Number of Line:";
		mnemonic = "N";
		key = "numb";
	}
	}
    }
}
spacer;
ok_cancel;
errtile;
}

ddelec:dialog{
label="Dien chieu sang ben ngoai";
:row{
	:button{
		label="File...";
		key="chonfile";
		mnemonic="F";
		fixed_width=true;
		width=10;
	}
	:edit_box{
		key="gofile";
		width=30;
	}
}
spacer;
:edit_box{
	label="Chu ghi tren cap........";
	key="ghichu";
	mnemonic="C";
}
:edit_box{
	label="Khoang cach ghi chu.....";
	key="dkc1";
	mnemonic="K";
}
:edit_box{
	label="Khoang cach giua cac den";
	key="dkc2";
	mnemonic="d";
}
spacer;
ok_cancel;
errtile;
}

///// Bo tri bu long

ddbolt : dialog {
label = "Bolt Arrangement Plan";
spacer_3;
: row {
	spacer_3;
	: button {
		label = "  File...  ";
		fixed_width = true;
		key = "chonfile";
		mnemonic = "F";
	}
	: edit_box {
		key = "gofile";
		edit_width = 45;
	}
	spacer_3;
	spacer_3;
}
spacer_3;
: row {
	: column {
		: list_box {
			label = "Select Name";
			key = "list_cc";
			width = 15;
			height =13;
		}
		: edit_box {
			key = "ctenc";
		}
		: button {
			label = "New Name";
			key = "cnew";
			mnemonic = "N";
		}
	}
	spacer_3;
	: column {
		: row {
			: column {
				: text {
					label = " Type of Group";
				}
				: text {
					key = "cname";
					alignment = centered;
				}
				: image_button {
					key = "cicon";
					width = 7;
					height = 7;
					aspect_ratio = 1;
					color = 0;
				}
				: button {
					label = " Detail... ";
					key = "detail";
					mnemonic = "D";
				}
				: edit_box {
					label = "Dx    ";
					key = "cdx";
				}
				: edit_box {
					label = "Dy    ";
					key = "cdy";
				}
				: edit_box {
					label = "Scale";
					key = "ctile";
				}
			}
			spacer_3;
			: column {
			   : row {
				: edit_box {
					label = "X1";
					key = "cxx_1";
				}
				: edit_box {
					label = "Y1";
					key = "cyy_1";
				}
			   }
			   : row {
				: edit_box {
					label = "X2";
					key = "cxx_2";
				}
				: edit_box {
					label = "Y2";
					key = "cyy_2";
				}
			   }
			   : row {
				: edit_box {
					label = "X3";
					key = "cxx_3";
				}
				: edit_box {
					label = "Y3";
					key = "cyy_3";
				}
			   }
			   : row {
				: edit_box {
					label = "X4";
					key = "cxx_4";
				}
				: edit_box {
					label = "Y4";
					key = "cyy_4";
				}
			   }
			   : row {
				: edit_box {
					label = "X5";
					key = "cxx_5";
				}
				: edit_box {
					label = "Y5";
					key = "cyy_5";
				}
			   }
			   : row {
				: edit_box {
					label = "X6";
					key = "cxx_6";
				}
				: edit_box {
					label = "Y6";
					key = "cyy_6";
				}
			   }
			   : row {
				: edit_box {
					label = "X7";
					key = "cxx_7";
				}
				: edit_box {
					label = "Y7";
					key = "cyy_7";
				}
			   }
			   : row {
				: edit_box {
					label = "X8";
					key = "cxx_8";
				}
				: edit_box {
					label = "Y8";
					key = "cyy_8";
				}
			   }
			   : row {
				: row {
					label = "Dimensioning";
					: radio_button {
						label = "All";
						mnemonic = "A";
						key = "dim_all";
					}
					: radio_button {
						label = "First";
						mnemonic = "F";
						key = "dim_first";
					}
					: radio_button {
						label = "None";
						mnemonic = "o";
						key = "dim_none";
					}
				}

			   }
			}
		}
	}
}
spacer_1;
: row {
	spacer_1;
	: button {
		label = "Save List";
		key = "save_l";
		mnemonic = "S";
	}
	spacer_1;
	: button {
		label = "Preview";
		key = "vprev";
		mnemonic = "P";
	}
	spacer_1;
	: button {
		label = "Apply";
		key = "vapply";
		mnemonic = "A";
	}
	spacer_1;
	cancel_button;
	spacer_1;
}
errtile;
}

///// Bo tri coc

coc_icon : dialog {
label = "Select Type of Pile Group";
: row {
	: column {
		:my_image_button { key = "pile1";}
		:text {	label = " PILE1";}
	}
	: column {
		:my_image_button { key = "pile2";}
		:text {	label = " PILE2";}
	}
	: column {
		:my_image_button { key = "pile3";}
		:text {	label = " PILE3";}
	}
	: column {
		:my_image_button { key = "pile4";}
		:text {	label = " PILE4";}
	}
}
: row {
	: column {
		:my_image_button { key = "pile5";}
		:text {	label = " PILE5";}
	}
	: column {
		:my_image_button { key = "pile6";}
		:text {	label = " PILE6";}
	}
	: column {
		:my_image_button { key = "pile7";}
		:text {	label = " PILE7";}
	}
	: column {
		:my_image_button { key = "pile8";}
		:text {	label = " PILE8";}
	}
}
ok_cancel;
}

my_image_button : image_button {
	width = 14;
	aspect_ratio = 1;
	color = 0;
	allow_accept = true;
}

ddetail : dialog {
label = "Detail of Bolt";
: column {
	my_sub_2;
}
spacer;
ok_cancel;
}

dd_list : dialog {
label = "Detail of Bolt";
: column {
	my_sub_1;
	my_sub_2;
}
spacer;
ok_cancel;
}

my_sub_1 : row {
	: list_box {
		label = "Select Name";
		key = "list_bb";
		width = 12;
		height = 6;
	}
	spacer_3;
	: column {
		label = "Quantity";
		: edit_box {
			label = "Group ";
			key = "sl_group";
		}
		: edit_box {
			label = "Item  ";
			key = "sl_item";
		}
		: edit_box {
			label = "Total ";
			key = "total";
		}
		spacer_3;
		spacer_3;
	}
}

my_sub_2 : column {
	: image_button {
		key = "bicon";
		width = 12;
		height = 7;
		aspect_ratio = 1;
		color = 0;
	}
	: row {
	   : column {
		: edit_box {
			label = "Diameter ";
			key = "diamet";
		}
		: edit_box {
			label = "Size A   ";
			key = "binha";
		}
		: edit_box {
			label = "Size B   ";
			key = "binhb";
		}
	   }
	   spacer_3;
	   : column {
		: edit_box {
			label = "Size C";
			key = "binhc";
		}
		: edit_box {
			label = "Size D";
			key = "binhd";
		}
		: edit_box {
			label = "Size R";
			key = "binhr";
		}

	   } 
	}
}

ddcoc : dialog {
label = "Pile Arrangement";
: row {
	: column {
		: list_box {
			label = "Select Name";
			key = "list_cc";
			width = 15;
			height =13;
		}
		: edit_box {
			key = "ctenc";
		}
		: button {
			label = "New Name";
			key = "cnew";
			mnemonic = "N";
		}
	}
	spacer_1;
	: column {
		: row {
			: button {
				label = "File...";
				key = "chonfile";
				mnemonic = "F";
			}
			: edit_box {
				key = "gofile";
				width = 30;
			}
		}
		: row {
			: column {
				: text {
					label = "Type of Pile Group";
				}
				: image_button {
					key = "cicon";
					width = 12;
					height = 8;
					aspect_ratio = 1;
					color = 0;
				}
				: text {
					key = "cname";
					alignment = centered;
				}
				: edit_box {
					label = "   Dx";
					key = "cdx";
				}
				: edit_box {
					label = "   Dy";
					key = "cdy";
				}
				: edit_box {
					label = "Scale";
					key = "ctile";
				}
			}
			spacer_1;
			: column {
				: edit_box {
					label = "X1";
					key = "cxx_1";
				}
				: edit_box {
					label = "X2";
					key = "cxx_2";
				}
				: edit_box {
					label = "X3";
					key = "cxx_3";
				}
				: edit_box {
					label = "X4";
					key = "cxx_4";
				}
				: edit_box {
					label = "X5";
					key = "cxx_5";
				}
				: edit_box {
					label = "X6";
					key = "cxx_6";
				}
				: edit_box {
					label = "X7";
					key = "cxx_7";
				}
				: edit_box {
					label = "X8";
					key = "cxx_8";
				}
			}
			: column {
				: edit_box {
					label = "Y1";
					key = "cyy_1";
				}
				: edit_box {
					label = "Y2";
					key = "cyy_2";
				}
				: edit_box {
					label = "Y3";
					key = "cyy_3";
				}
				: edit_box {
					label = "Y4";
					key = "cyy_4";
				}
				: edit_box {
					label = "Y5";
					key = "cyy_5";
				}
				: edit_box {
					label = "Y6";
					key = "cyy_6";
				}
				: edit_box {
					label = "Y7";
					key = "cyy_7";
				}
				: edit_box {
					label = "Y8";
					key = "cyy_8";
				}
			}
		}
	}
}
spacer_1;
: row {
	spacer_1;
	: button {
		label = "Save List";
		key = "save_l";
		mnemonic = "S";
	}
	spacer_1;
	: button {
		label = "Preview";
		key = "vprev";
		mnemonic = "P";
	}
	spacer_1;
	: button {
		label = "Apply";
		key = "vapply";
		mnemonic = "A";
	}
	spacer_1;
	cancel_button;
	spacer_1;
}
errtile;
}

///// Bo tri mong

ddmong : dialog {
label = "Foundation Arrangement";
: row {
	: button {
		label = "File...";
		key = "chonfile";
		mnemonic = "F";
		fixed_width = true;
		width = 10;
	}
	: edit_box {
		key = "gofile";
		width = 27;
	}
}
: row {
	: column {
		spacer;
		: list_box {
			label = "Select Name";
			key = "list_nn";
			width = 20;
			height =12;
		}
		: edit_box {
			key = "vtenm";
		}
		: row {
		: column {
		: button {
			label = "New Name";
			key = "vnew";
			mnemonic = "N";
		}
		: button {
			label = "Preview";
			key = "vprev";
			mnemonic = "P";
		}
		}
		: column {
		: button {
			label = "Apply";
			key = "vapply";
			mnemonic = "A";
		}
		cancel_button;
		}
		}
	}
	spacer_1;
	: column {
		: image_button {
			key = "vicon";
			width = 12;
			aspect_ratio = 1;
			color = 0;
		}
		: text {
			key = "vname";
			alignment = centered;
		}
		: boxed_column {
			label = "Dimensions:";
			: edit_box {
				label = "Size a";
				key = "vkta";
			}
			: edit_box {
				label = "Size b";
				key = "vktb";
			}
		}
		: boxed_column {
			label = "Tolerances:";
			: edit_box {
				label = "Dx";
				key = "vlechx";
			}
			: edit_box {
				label = "Dy";
				key = "vlechy";
			}
		}
		: edit_box {
			label = "Scale";
			key = "vtile";
		}
	}
}
errtile;
}

mong_icon : dialog {
label = "Select Pile";
: row {
	: column {
		:m_image_button { key = "mong1";}
		:text {	label = " MONG1";}
	}
	: column {
		:m_image_button { key = "mong2";}
		:text {	label = " MONG2";}
	}
	: column {
		:m_image_button { key = "mong3";}
		:text {	label = " MONG3";}
	}
	: column {
		:m_image_button { key = "mong4";}
		:text {	label = " MONG4";}
	}
}
: row {
	: column {
		:m_image_button { key = "mong5";}
		:text {	label = " MONG5";}
	}
	: column {
		:m_image_button { key = "mong6";}
		:text {	label = " MONG6";}
	}
	: column {
		:m_image_button { key = "mong7";}
		:text {	label = " MONG7";}
	}
	: column {
		:m_image_button { key = "mong8";}
		:text {	label = " MONG8";}
	}
}
: row {
	: column {
		:m_image_button { key = "mong9";}
		:text {	label = " MONG9";}
	}
	: column {
		:m_image_button { key = "mong10";}
		:text {	label = " MONG10";}
	}
	: column {
		:m_image_button { key = "mong11";}
		:text {	label = " MONG11";}
	}
	: column {
		:m_image_button { key = "mong12";}
		:text {	label = " MONG12";}
	}
}
ok_cancel;
}

m_image_button : image_button {
	width = 8;
	aspect_ratio = 1;
	color = 0;
	allow_accept = true;
}

///// Ve duong ong

ddnuoc : dialog {
label = "Cap thoat nuoc ben ngoai";
: row {
	: button {
		label = "File...";
		key = "chonfile";
		mnemonic = "F";
		fixed_width = true;
		width = 10;
	}
	: edit_box {
		key = "gofile";
		width = 30;
	}
}

: row {
	: column {
		: list_box {
			label = "Line Type";
			key = "ltype_lst";
			width = 18;
			height = 8;
		}
	}
	: column {
		spacer;
		: toggle {
			label = "Ban ve mat bang";
			key = "matbang";
			mnemonic = "M";
		}
		: edit_box {
			label = "Line Width";
			key = "gowid";
			mnemonic = "W";
		}
		spacer;
	}
}

spacer;

: row	{
	spacer;
	: button {
		label = "Preview";
		key = "vprev";
		mnemonic = "P";
	}
	spacer;
	: button {
		label = "Apply";
		key = "vapply";
		mnemonic = "A";
	}
	spacer;
	cancel_button;
	spacer;
}
errtile;
}

//// Ve chi tiet ho nuoc

det_water : dialog {
label = "Chi tiet ho tham";
: row {
	: column {
		: radio_button {
			label = "Nhanh 1";
			key = "nhh1";
		}
		: radio_button {
			label = "Nhanh 2";
			key = "nhh2";
		}
		: radio_button {
			label = "Nhanh 3";
			key = "nhh3";
		}
		: radio_button {
			label = "Nhanh 4";
			key = "nhh4";
		}
	}
	: column {
		: text {
			key = "txt1";
		}
		: text {
			key = "txt2";
		}
		: text {
			key = "txt3";
		}
		: text {
			key = "txt4";
		}
	}
	: image_button {
		key = "wicon";
		width = 12;
		aspect_ratio = 1;
		color = 0;
	}
}
: row {
	: list_box {
		label = "Detail";
		key = "lst_det";
		width = 10;
		height =6;
	}
	: column {
		spacer;
		: button {
			label = "Add";
			key = "det_add";
			mnemonic = "A";
		}
		: button {
			label = "Delete";
			key = "det_rem";
			mnemonic = "D";
		}
		: button {
			label = "Del All";
			key = "rem_all";
			mnemonic = "e";
		}
	}
}
spacer_1;
: row {
	: button {
		label = "Preview";
		key = "wprev";
		mnemonic = "P";
	}
	: button {
		label = "Apply";
		key = "wapply";
		mnemonic = "p";
	}
	cancel_button;
}
errtile;
}

////////
det_icon : dialog {
label = "Select one of these details";
: row {
	: column {
		:imabutt { key = "VANBICH";}
		:text {	label = "VAN BICH";}
	}
	: column {
		:imabutt { key = "DAU_BAT_1";}
		:text {	label = "DAU BAT 1";}
	}
	: column {
		:imabutt { key = "DAU_BAT_2";}
		:text {	label = "DAU BAT 2";}
	}
	: column {
		:imabutt { key = "ONG_1";}
		:text {	label = "ONG XUOI";}
	}
	: column {
		:imabutt { key = "ONG_2";}
		:text {	label = "ONG NGUOC";}
	}
}
: row {
	: column {
		:imabutt { key = "CONBICH";}
		:text {	label = "CON BICH";}
	}
	: column {
		:imabutt { key = "BICH";}
		:text {	label = "BICH";}
	}
	: column {
		:imabutt { key = "MANGXONG";}
		:text {	label = "MANG XONG";}
	}
	: column {
		:imabutt { key = "HYDRANT";}
		:text {	label = "H.CUU HOA";}
	}
	: column {
		:imabutt { key = "THEM1";}
		:text {	label = "";}
	}
}
spacr_1;
spacr_1;
spacr_1;
: row {
	spacr_1;
	: edit_box {
		label = "Qui Cach chi tiet";
		fixed_width = true;
		edit_width = 15;
		key = "loai";
	}
	spacr_1;
}
spacr_1;
spacr_1;
spacr_1;
ok_cancel;
}

imabutt : image_button {
	width = 12;
	aspect_ratio = 1;
	color = 0;
	allow_accept = true;
}

wat_alert : dialog {
label = "??? ??? ??? ???";
spacr_1;
: text {
	key = "waler1";
	alignment = centered;
	width = 50;
}
: text {
	key = "waler2";
	alignment = centered;
}
spacr_1;
ok_cancel;
}

ddlegend : dialog {
label = "Legend";
: row {
	: button {
		label = "File1..";
		key = "chonf1";
		mnemonic = "1";
		width = 10;
	}
	: edit_box {
		key = "gof1";
		width = 37;
	}
}
: row {
	: button {
		label = "File2..";
		key = "chonf2";
		mnemonic = "2";
		width = 10;
	}
	: edit_box {
		key = "gof2";
		width = 37;
	}
}
: row {
	: edit_box {
		label = "Interline:";
		mnemonic = "l";
		key = "kcline";
	}
	: edit_box {
		label = "Interparagraph:";
		mnemonic = "p";
		key = "kcpara";
	}
}
: row {
	: edit_box {
		label = "From Shape to Text:";
		mnemonic = "F";
		key = "kcshape";
	}
	: edit_box {
		label = "Column:";
		mnemonic = "C";
		key = "colnum";
	}
}
spacer;
ok_cancel;
errtile;
}

ddlke : dialog {
label = "List of Equipment and Material";
: row {
	: button {
		label = "File1..";
		key = "chonf1";
		mnemonic = "1";
		width = 10;
	}
	: edit_box {
		key = "gof1";
		width = 37;
	}
}
: row {
	: button {
		label = "File2..";
		key = "chonf2";
		mnemonic = "2";
		width = 10;
	}
	: edit_box {
		key = "gof2";
		width = 37;
	}
}
: row {
	: column {
		: edit_box {
			label = "Interline......";
			mnemonic = "I";
			key = "itline";
		}
		: edit_box {
			label = "Heigh of Text..";
			mnemonic = "H";
			key = "hoftxt";
		}
		: edit_box {
			label = "Lines per Table";
			mnemonic = "L";
			key = "numline";
		}
	}
	spacer;
	: column {
		spacer;
		: toggle  {
			label = "Vietnam";
			mnemonic = "V";
			key = "viet";
		}
		: toggle  {
			label = "English";
			mnemonic = "E";
			key = "anh";
		}
		spacer;
	}
}
spacer;
ok_cancel;
errtile;
}

ddkten : dialog {
 label= "Select...";
 spacer;
 : column {
	fixed_width = true;
	: popup_list {
		label = "Cong trinh";
		mnemonic = "C";
		key = "ctrinh";
		edit_width = 40;
	}
	: popup_list {
		label = "Hang muc..";
		mnemonic = "H";
		key = "hamuc";
		edit_width = 40;
	}
	: popup_list {
		label = "Phan viec (XD,MB,DI,CN...)";
		mnemonic = "P";
		key = "pviec";
		edit_width = 24;
	}
	: popup_list {
		label = "So hieu ban ve............";
		mnemonic = "S";
		key = "shbv";
		edit_width = 24;
	}
	: edit_box {
		label = "Nguoi kiem tra: ";
		mnemonic = "N";
		key = "nguoi2";
	}
	: edit_box {
		label = "Thiet ke chinh: ";
		mnemonic = "T";
		key = "nguoi3";
	}
	: edit_box {
		label = "Thiet ke :";
		mnemonic = "k";
		key = "nguoi4";
	}
	: edit_box {
		label = "Nguoi ve :";
		mnemonic = "o";
		key = "nguoi5";
	}
	: edit_box {
		label = "Ten file goc :";
		mnemonic = "f";
		key = "bangoc";
	}
 }
 spacer;
 ok_cancel;
 errtile;
}

ddbvlist : dialog {
label = "Drawing List";
fixed_width = true;
: popup_list {
	label = "Project";
	mnemonic = "P";
	key = "cong";
	edit_width = 35;
}
: popup_list {
	label = "Item:";
	mnemonic = "I";
	key = "sele_it";
	edit_width = 35;
}
: row {
	: list_box {
		label = "Parts:        ";
		key = "lst_part";
		height =10;
	}
	: column {
		spacer;
		: button {
			label = "Add One";
			key = "addpart";
			mnemonic = "O";
		}
		: button {
			label = "Add All";
			key = "allpart";
			mnemonic = "A";
		}
		: button {
			label = "Del";
			key = "delpart";
			mnemonic = "D";
		}
		spacer;
	}
	: list_box {
		label = "Selected Parts";
		key = "lst_sele";
		height =10;
	}
}
: row {
	: edit_box {
		label = "InterLine: ";
		mnemonic = "L";
		key = "intlin";
	}
	: edit_box {
		label = "InterParagrap: ";
		mnemonic = "P";
		key = "intpara";
	}
}
spacer;
ok_cancel;
errtile;
}
