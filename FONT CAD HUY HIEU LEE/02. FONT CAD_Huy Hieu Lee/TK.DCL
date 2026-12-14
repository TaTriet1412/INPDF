
/* Next available MSG number is  7 */

//----------------------------------------------------------------------------
//
//   TK.DCL   Version 1.0
//
//   Copyright (C) 1996-1997 by Pham Hoang Anh, HaNoi UOCE.
//
//----------------------------------------------------------------------------
//
//   TK.dcl - Ucs presets selection dialogue.
//
//----------------------------------------------------------------------------
dcl_settings : default_dcl_settings { audit_level = 0; }

number_box1 : edit_box {
	      edit_width = 9;
}
//----------------------- Kieu thep Dialog -----------------------------------
tk_lib : dialog {
  aspect_ratio = 0;
  label = /*MSG1*/"Rebars";
//  initial_focus = "tk_1";
  : column {
    : row {
      : image_button {
        key = "tk_1";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
      : image_button {
        key = "tk_2";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
      : image_button {
        key = "tk_3";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
      : image_button {
        key = "tk_4";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
    }
    : row {
      : image_button {
        key = "tk_5";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
      : image_button {
        key = "tk_6";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
      : image_button {
        key = "tk_7";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
      : image_button {
        key = "tk_8";
        width = 13;
        aspect_ratio = 1.0;
        color = 0;
        allow_accept = true;
      }
    }
    spacer_1;
    : row {
      spacer_1;
      : button   {
        label    =  /*MSG2*/"Previous" ;
        key      =  "previous" ;
        mnemonic =  /*MSG3*/"P" ;
        fixed_width  =  true ;
        width    =  13;
        alignment = centered;
      }
      : button   {
        label    =  /*MSG4*/"Next" ;
        key      =  "next" ;
        mnemonic =  /*MSG5*/"N" ;
        fixed_width  =  true ;
        width    =  13;
        alignment = centered;
      }
      : button   {
        label    =  /*MSG6*/"Cancel" ;
        key      =  "cancel" ;
        mnemonic =  /*MSG7*/"C" ;
        fixed_width  =  true ;
        width    =  13;
        alignment = centered;
        is_cancel = true;
      }
      spacer_1;
    }
  }
  spacer_1;
}
//----------------------- Modify dialog --------------------------------------
tk_mod : dialog {
      label     =  /*MSG101*/"Hieu chinh TK";
      initial_focus = "dk";
        : boxed_column {
          : number_box1 {
            label    =  /*MSG103*/" So hieu thep " ;
            key      =  "sh" ;
          }
          : number_box1 {
            label    =  /*MSG104*/" Duong kinh " ;
            key      =  "dk" ;
          }
          : number_box1 {
            label    =  /*MSG103*/" Chieu dai L1 " ;
            key      =  "l1" ;
          }
          : number_box1 {
            label    =  /*MSG103*/" Chieu dai L2 " ;
            key      =  "l2" ;
          }
          : number_box1 {
            label    =  /*MSG103*/" Chieu dai L3 " ;
            key      =  "l3" ;
          }
          : number_box1 {
            label    =  /*MSG104*/" So luong cho 1 cau kien " ;
            key      =  "sl1" ;
          }
          : number_box1 {
            label    =  /*MSG104*/" So luong cau kien " ;
            key      =  "slck" ;
          }
        }
        spacer;
        : row {
//          spacer_1;
          : button   {
            label    =  /*MSG201*/"Chap thuan" ;
            key      =  "nhan" ;
            mnemonic =  /*MSG202*/"C" ;
//            fixed_width  =  true ;
//            width    =  9;
            alignment = centered;
          }
          : button   {
            label    =  /*MSG205*/" Huy bo " ;
            key      =  "huy" ;
            mnemonic =  /*MSG206*/"H" ;
//            fixed_width  =  true ;
//            width    =  9;
            alignment = centered;
          }
          : button   {
            label    =  /*MSG205*/" Thoat " ;
            key      =  "thoat" ;
            mnemonic =  /*MSG206*/"T" ;
//            fixed_width  =  true ;
//            width    =  9;
            alignment = centered;
            is_cancel = true;
          }
//          spacer_1;
        }
      errtile;
}
