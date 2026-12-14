// INPDF.dcl - Hop thoai INPDF (2 ngon ngu: Tieng Viet / English)
// Chu tieng Viet duoc ma hoa \U+XXXX (file thuan ASCII) de khong bi loi font
// tren moi ban AutoCAD. Bam "Tieng Viet" / "English" de doi ngon ngu ngay lap tuc.

//------------------------------------------------------------------ TIENG VIET
inpdf_vi : dialog {
  label = "IN T\U+1EF0 \U+0110\U+1ED8NG G\U+1ED8P PDF (INPDF)";

  : row {
    : text { label = "Ng\U+00F4n ng\U+1EEF / Language:"; width = 22; fixed_width = true; }
    : radio_row {
      key = "lang";
      : radio_button { key = "vi"; label = "Ti\U+1EBFng Vi\U+1EC7t"; }
      : radio_button { key = "en"; label = "English"; }
    }
  }

  : boxed_column {
    label = "1. Ph\U+1EA1m vi in / Ch\U+1ECDn khung b\U+1EA3n v\U+1EBD";
    : radio_column {
      key = "mode";
      : radio_button { key = "m1"; label = "1. Qu\U+00E9t ch\U+1ECDn khung in tr\U+1EF1c ti\U+1EBFp tr\U+00EAn b\U+1EA3n v\U+1EBD"; }
      : radio_button { key = "m2"; label = "2. In to\U+00E0n b\U+1ED9 khung trong tab hi\U+1EC7n h\U+00E0nh (theo 1 khung m\U+1EABu)"; }
      : radio_button { key = "m3"; label = "3. In to\U+00E0n b\U+1ED9 khung trong T\U+1EA4T C\U+1EA2 Layout (theo 1 khung m\U+1EABu)"; }
    }
    : row {
      : button { key = "pick"; label = ">> Ch\U+1ECDn khung t\U+00EAn m\U+1EABu <<"; width = 36; fixed_width = true; }
      : text   { key = "picktxt"; label = "Ch\U+01B0a ch\U+1ECDn khung"; width = 42; }
    }
  }

  : boxed_column {
    label = "2. M\U+00E1y in, kh\U+1ED5 gi\U+1EA5y v\U+00E0 b\U+1EA3ng n\U+00E9t";
    : row {
      : text { label = "M\U+00E1y in:"; width = 18; fixed_width = true; }
      : popup_list { key = "dev"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Kh\U+1ED5 gi\U+1EA5y:"; width = 18; fixed_width = true; }
      : popup_list { key = "media"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "B\U+1EA3ng n\U+00E9t (CTB):"; width = 18; fixed_width = true; }
      : popup_list { key = "ctb"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Xoay kh\U+1ED5 gi\U+1EA5y:"; width = 18; fixed_width = true; }
      : popup_list {
        key = "rot"; width = 56; fixed_width = true;
        list = "T\U+1EF1 \U+0111\U+1ED9ng xoay Ngang/D\U+1ECDc theo khung\nLu\U+00F4n in kh\U+1ED5 Ngang\nLu\U+00F4n in kh\U+1ED5 D\U+1ECDc";
      }
    }
  }

  : boxed_column {
    label = "3. Th\U+1EE9 t\U+1EF1 s\U+1EAFp x\U+1EBFp trang in";
    : radio_row {
      key = "order";
      : radio_button { key = "o0"; label = "Tr\U+00E1i - Ph\U+1EA3i, Tr\U+00EAn - D\U+01B0\U+1EDBi (h\U+00E0ng ngang)"; }
      : radio_button { key = "o1"; label = "Tr\U+00EAn - D\U+01B0\U+1EDBi, Tr\U+00E1i - Ph\U+1EA3i (c\U+1ED9t d\U+1ECDc)"; }
    }
    : toggle { key = "click"; label = "Ch\U+1ECDn l\U+1EA7n l\U+01B0\U+1EE3t t\U+1EEBng khung theo th\U+1EE9 t\U+1EF1 b\U+1EA5m chu\U+1ED9t"; }
  }

  : boxed_column {
    label = "4. T\U+00F9y ch\U+1ECDn xu\U+1EA5t v\U+00E0 g\U+1ED9p PDF";
    : toggle { key = "cover"; label = "In th\U+00EAm b\U+00ECa - qu\U+00E9t ri\U+00EAng block/polyline, \U+0111\U+01B0a l\U+00EAn \U+0111\U+1EA7u PDF"; }
    : toggle { key = "merge"; label = "T\U+1EF1 \U+0111\U+1ED9ng g\U+1ED9p t\U+1EA5t c\U+1EA3 trang th\U+00E0nh 1 file PDF duy nh\U+1EA5t"; }
    : toggle { key = "keep";  label = "Gi\U+1EEF l\U+1EA1i c\U+00E1c file PDF t\U+1EEBng trang sau khi g\U+1ED9p"; }
    : toggle { key = "open";  label = "T\U+1EF1 \U+0111\U+1ED9ng m\U+1EDF k\U+1EBFt qu\U+1EA3 sau khi in xong"; }
    : row {
      : text { label = "Th\U+01B0 m\U+1EE5c l\U+01B0u:"; width = 18; fixed_width = true; }
      : edit_box { key = "folder"; edit_width = 40; }
      : button { key = "browse"; label = "Ch\U+1ECDn..."; width = 12; fixed_width = true; }
    }
    : row {
      : text { label = "T\U+00EAn file:"; width = 18; fixed_width = true; }
      : edit_box { key = "fname"; edit_width = 56; }
    }
  }

  : text { key = "msg"; label = "B\U+1EA5m In, sau \U+0111\U+00F3 qu\U+00E9t ch\U+1ECDn v\U+00F9ng khung c\U+1EA7n in m\U+1ED9t l\U+1EA7n."; }

  : row {
    alignment = centered; fixed_width = true;
    : button { key = "accept"; label = "In";  is_default = true; width = 14; fixed_width = true; }
    : button { key = "cancel"; label = "H\U+1EE7y"; is_cancel = true;  width = 14; fixed_width = true; }
  }
}

//------------------------------------------------------------------ ENGLISH
inpdf_en : dialog {
  label = "AUTO PLOT & MERGE PDF (INPDF)";

  : row {
    : text { label = "Ng\U+00F4n ng\U+1EEF / Language:"; width = 22; fixed_width = true; }
    : radio_row {
      key = "lang";
      : radio_button { key = "vi"; label = "Ti\U+1EBFng Vi\U+1EC7t"; }
      : radio_button { key = "en"; label = "English"; }
    }
  }

  : boxed_column {
    label = "1. Plot range / Frame selection";
    : radio_column {
      key = "mode";
      : radio_button { key = "m1"; label = "1. Select frames directly in the drawing"; }
      : radio_button { key = "m2"; label = "2. Plot all frames in the current tab (by sample frame)"; }
      : radio_button { key = "m3"; label = "3. Plot all frames in ALL Layouts (by sample frame)"; }
    }
    : row {
      : button { key = "pick"; label = ">> Pick sample title block <<"; width = 36; fixed_width = true; }
      : text   { key = "picktxt"; label = "No frame selected"; width = 42; }
    }
  }

  : boxed_column {
    label = "2. Printer, paper size and plot style";
    : row {
      : text { label = "Printer:"; width = 18; fixed_width = true; }
      : popup_list { key = "dev"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Paper size:"; width = 18; fixed_width = true; }
      : popup_list { key = "media"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Plot style (CTB):"; width = 18; fixed_width = true; }
      : popup_list { key = "ctb"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Orientation:"; width = 18; fixed_width = true; }
      : popup_list {
        key = "rot"; width = 56; fixed_width = true;
        list = "Auto Landscape/Portrait by frame\nAlways Landscape\nAlways Portrait";
      }
    }
  }

  : boxed_column {
    label = "3. Page order";
    : radio_row {
      key = "order";
      : radio_button { key = "o0"; label = "Left - Right, Top - Bottom (rows)"; }
      : radio_button { key = "o1"; label = "Top - Bottom, Left - Right (columns)"; }
    }
    : toggle { key = "click"; label = "Pick frames one by one in click order"; }
  }

  : boxed_column {
    label = "4. Output and merge options";
    : toggle { key = "cover"; label = "Add cover page - pick a block/polyline, put it first"; }
    : toggle { key = "merge"; label = "Merge all pages into a single PDF file"; }
    : toggle { key = "keep";  label = "Keep single-page PDF files after merging"; }
    : toggle { key = "open";  label = "Open result when finished"; }
    : row {
      : text { label = "Save folder:"; width = 18; fixed_width = true; }
      : edit_box { key = "folder"; edit_width = 40; }
      : button { key = "browse"; label = "Browse..."; width = 12; fixed_width = true; }
    }
    : row {
      : text { label = "File name:"; width = 18; fixed_width = true; }
      : edit_box { key = "fname"; edit_width = 56; }
    }
  }

  : text { key = "msg"; label = "Click Plot, then window-select the frames to plot once."; }

  : row {
    alignment = centered; fixed_width = true;
    : button { key = "accept"; label = "Plot";   is_default = true; width = 14; fixed_width = true; }
    : button { key = "cancel"; label = "Cancel"; is_cancel = true;  width = 14; fixed_width = true; }
  }
}
