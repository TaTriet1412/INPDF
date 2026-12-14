// INPDF.dcl - Hop thoai in tu dong gop PDF (ban viet lai, khong gioi han)
// Luu file nay dang UTF-8 (AutoCAD 2021+ hien thi tieng Viet co dau).

inpdf : dialog {
  label = "IN TỰ ĐỘNG GỘP PDF (INPDF)";

  : boxed_column {
    label = "1. Phạm vi in / Chọn khung bản vẽ";
    : radio_column {
      key = "mode";
      : radio_button { key = "m1"; label = "1. Quét chọn khung in trực tiếp trên bản vẽ"; }
      : radio_button { key = "m2"; label = "2. In toàn bộ khung trong tab hiện hành (theo 1 khung mẫu)"; }
      : radio_button { key = "m3"; label = "3. In toàn bộ khung trong TẤT CẢ Layout (theo 1 khung mẫu)"; }
    }
    : row {
      : button { key = "pick"; label = ">> Chọn khung tên mẫu <<"; width = 36; fixed_width = true; }
      : text   { key = "picktxt"; label = "Chưa chọn khung"; width = 42; }
    }
  }

  : boxed_column {
    label = "2. Máy in, khổ giấy và bảng nét";
    : row {
      : text { label = "Máy in:"; width = 18; fixed_width = true; }
      : popup_list { key = "dev"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Khổ giấy:"; width = 18; fixed_width = true; }
      : popup_list { key = "media"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Bảng nét (CTB):"; width = 18; fixed_width = true; }
      : popup_list { key = "ctb"; width = 56; fixed_width = true; }
    }
    : row {
      : text { label = "Xoay khổ giấy:"; width = 18; fixed_width = true; }
      : popup_list {
        key = "rot"; width = 56; fixed_width = true;
        list = "Tự động xoay Ngang/Dọc theo khung\nLuôn in khổ Ngang\nLuôn in khổ Dọc";
      }
    }
  }

  : boxed_column {
    label = "3. Thứ tự sắp xếp trang in";
    : radio_row {
      key = "order";
      : radio_button { key = "o0"; label = "Trái – Phải, Trên – Dưới (hàng ngang)"; }
      : radio_button { key = "o1"; label = "Trên – Dưới, Trái – Phải (cột dọc)"; }
    }
    : toggle { key = "click"; label = "Chọn lần lượt từng khung theo thứ tự bấm chuột"; }
  }

  : boxed_column {
    label = "4. Tùy chọn xuất và gộp PDF";
    : toggle { key = "cover"; label = "In thêm bìa — quét riêng block/polyline, đưa lên đầu PDF"; }
    : toggle { key = "merge"; label = "Tự động gộp tất cả trang thành 1 file PDF duy nhất"; }
    : toggle { key = "keep";  label = "Giữ lại các file PDF từng trang sau khi gộp"; }
    : toggle { key = "open";  label = "Tự động mở kết quả sau khi in xong"; }
    : row {
      : text { label = "Thư mục lưu:"; width = 18; fixed_width = true; }
      : edit_box { key = "folder"; edit_width = 40; }
      : button { key = "browse"; label = "Chọn..."; width = 12; fixed_width = true; }
    }
    : row {
      : text { label = "Tên file:"; width = 18; fixed_width = true; }
      : edit_box { key = "fname"; edit_width = 56; }
    }
  }

  : text { key = "msg"; label = "Bấm In PDF, sau đó quét chọn vùng khung cần in một lần."; }

  : row {
    alignment = centered; fixed_width = true;
    : button { key = "accept"; label = "In";  is_default = true; width = 14; fixed_width = true; }
    : button { key = "cancel"; label = "Hủy"; is_cancel = true;  width = 14; fixed_width = true; }
  }
}

