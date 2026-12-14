// TCT.dcl - Hop thoai Trich Chi Tiet (Tieng Viet / English)
// Ma hoa thuan ASCII (\U+XXXX) de khong loi font tren moi phien ban AutoCAD.

//------------------------------------------------------------------ TIENG VIET
tct_vi : dialog {
  label = "TR\U+00CDCH CHI TI\U+1EBET (TCT)";

  : row {
    : text { label = "Ng\U+00F4n ng\U+1EEF / Language:"; width = 22; fixed_width = true; }
    : radio_row {
      key = "lang";
      : radio_button { key = "vi"; label = "Ti\U+1EBFng Vi\U+1EC7t"; }
      : radio_button { key = "en"; label = "English"; }
    }
  }

  : boxed_column {
    label = "1. V\U+00F9ng c\U+1EA7n tr\U+00EDch & bi\U+00EAn d\U+1EA1ng";
    : radio_row {
      key = "shape";
      : radio_button { key = "rect";   label = "H\U+00ECnh ch\U+1EEF nh\U+1EADt (2 g\U+00F3c)"; }
      : radio_button { key = "circle"; label = "H\U+00ECnh tr\U+00F2n (t\U+00E2m & b\U+00E1n k\U+00EDnh)"; }
    }
    : toggle { key = "border"; label = "Gi\U+1EEF l\U+1EA1i khung vi\U+1EC1n bao quanh chi ti\U+1EBFt sau khi tr\U+00EDch"; }
  }

  : boxed_column {
    label = "2. T\U+1EC9 l\U+1EC7 Scale chi ti\U+1EBFt";
    : row {
      : text { label = "H\U+1EC7 s\U+1ED1 Scale (k):"; width = 20; fixed_width = true; }
      : edit_box { key = "scale"; edit_width = 14; }
      : text { label = "(VD: 2 -> 100x200 th\U+00E0nh 200x400)"; }
    }
    : row {
      : text { label = "Ch\U+1ECDn nhanh:"; width = 20; fixed_width = true; }
      : button { key = "s1"; label = "1x"; width = 7; fixed_width = true; }
      : button { key = "s2"; label = "2x"; width = 7; fixed_width = true; }
      : button { key = "s3"; label = "3x"; width = 7; fixed_width = true; }
      : button { key = "s5"; label = "5x"; width = 7; fixed_width = true; }
      : button { key = "s10"; label = "10x"; width = 7; fixed_width = true; }
    }
  }

  : boxed_column {
    label = "3. Dim theo t\U+1EC9 l\U+1EC7 sau khi tr\U+00EDch chi ti\U+1EBFt";
    : radio_column {
      key = "usedim";
      : radio_button { key = "dim_redim"; label = "1. X\U+00F3a dim c\U+0169 v\U+00E0 dim l\U+1EA1i theo t\U+1EC9 l\U+1EC7 (1/k)"; }
      : radio_button { key = "dim_clean"; label = "2. X\U+00F3a to\U+00E0n b\U+1ED9 dim v\U+00E0 text trong chi ti\U+1EBFt"; }
      : radio_button { key = "dim_keep";  label = "3. Gi\U+1EEF l\U+1EA1i to\U+00E0n b\U+1ED9 nh\U+1EEFng g\U+00EC trong khu v\U+1EF1c tr\U+00EDch"; }
    }
    : text { key = "diminfo"; label = "Ch\U+1EBF \U+0111\U+1ED9 1 gi\U+1EEF nguy\U+00EAn ki\U+1EC3u m\U+1EABu Dim hi\U+1EC7n t\U+1EA1i, ch\U+1EC9 \U+0111\U+1ED5i gi\U+00E1 tr\U+1ECB \U+0111o theo t\U+1EC9 l\U+1EC7 1/k."; }
  }

  : boxed_column {
    label = "4. Xu\U+1EA5t file chi ti\U+1EBFt (.dwg)";
    : toggle { key = "export"; label = "Xu\U+1EA5t chi ti\U+1EBFt v\U+1EEBa tr\U+00EDch ra file .dwg ri\U+00EAng"; }
    : row {
      : text { label = "Th\U+01B0 m\U+1EE5c xu\U+1EA5t:"; width = 16; fixed_width = true; }
      : edit_box { key = "folder"; edit_width = 36; }
      : button { key = "browse"; label = "Ch\U+1ECDn..."; width = 11; fixed_width = true; }
    }
    : row {
      : text { label = "T\U+00EAn file (.dwg):"; width = 16; fixed_width = true; }
      : edit_box { key = "fname"; edit_width = 48; }
    }
  }

  : text { key = "msg"; label = "B\U+1EA5m Tr\U+00EDch chi ti\U+1EBFt, sau \U+0111\U+00F3 ch\U+1ECDn v\U+00F9ng tr\U+00EDch tr\U+00EAn b\U+1EA3n v\U+1EBD."; }

  : row {
    alignment = centered; fixed_width = true;
    : button { key = "accept"; label = "Tr\U+00EDch chi ti\U+1EBFt"; is_default = true; width = 18; fixed_width = true; }
    : button { key = "cancel"; label = "H\U+1EE7y";            is_cancel = true;  width = 14; fixed_width = true; }
  }
}

//------------------------------------------------------------------ ENGLISH
tct_en : dialog {
  label = "EXTRACT DETAIL (TCT)";

  : row {
    : text { label = "Ng\U+00F4n ng\U+1EEF / Language:"; width = 22; fixed_width = true; }
    : radio_row {
      key = "lang";
      : radio_button { key = "vi"; label = "Ti\U+1EBFng Vi\U+1EC7t"; }
      : radio_button { key = "en"; label = "English"; }
    }
  }

  : boxed_column {
    label = "1. Detail region & boundary shape";
    : radio_row {
      key = "shape";
      : radio_button { key = "rect";   label = "Rectangle (2 corners)"; }
      : radio_button { key = "circle"; label = "Circle (center & radius)"; }
    }
    : toggle { key = "border"; label = "Keep boundary frame around extracted detail"; }
  }

  : boxed_column {
    label = "2. Detail scale factor";
    : row {
      : text { label = "Scale factor (k):"; width = 20; fixed_width = true; }
      : edit_box { key = "scale"; edit_width = 14; }
      : text { label = "(e.g. 2 -> 100x200 becomes 200x400)"; }
    }
    : row {
      : text { label = "Quick presets:"; width = 20; fixed_width = true; }
      : button { key = "s1"; label = "1x"; width = 7; fixed_width = true; }
      : button { key = "s2"; label = "2x"; width = 7; fixed_width = true; }
      : button { key = "s3"; label = "3x"; width = 7; fixed_width = true; }
      : button { key = "s5"; label = "5x"; width = 7; fixed_width = true; }
      : button { key = "s10"; label = "10x"; width = 7; fixed_width = true; }
    }
  }

  : boxed_column {
    label = "3. Scale-adjusted dimensioning after extraction";
    : radio_column {
      key = "usedim";
      : radio_button { key = "dim_redim"; label = "1. Remove old dims and re-dim by scale (1/k)"; }
      : radio_button { key = "dim_clean"; label = "2. Remove all dims and text in the extracted detail"; }
      : radio_button { key = "dim_keep";  label = "3. Keep everything inside the selected region"; }
    }
    : text { key = "diminfo"; label = "Mode 1 keeps current DimStyle unchanged, only adjusts dim values by 1/k."; }
  }

  : boxed_column {
    label = "4. Export detail file (.dwg)";
    : toggle { key = "export"; label = "Export extracted detail to a separate .dwg file"; }
    : row {
      : text { label = "Output folder:"; width = 16; fixed_width = true; }
      : edit_box { key = "folder"; edit_width = 36; }
      : button { key = "browse"; label = "Browse..."; width = 11; fixed_width = true; }
    }
    : row {
      : text { label = "File name (.dwg):"; width = 16; fixed_width = true; }
      : edit_box { key = "fname"; edit_width = 48; }
    }
  }

  : text { key = "msg"; label = "Click Extract, then pick the detail area in the drawing."; }

  : row {
    alignment = centered; fixed_width = true;
    : button { key = "accept"; label = "Extract"; is_default = true; width = 18; fixed_width = true; }
    : button { key = "cancel"; label = "Cancel";  is_cancel = true;  width = 14; fixed_width = true; }
  }
}
