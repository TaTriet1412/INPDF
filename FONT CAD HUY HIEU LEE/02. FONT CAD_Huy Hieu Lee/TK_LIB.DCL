
/* Next available MSG number is  7 */

//----------------------------------------------------------------------------
//
//   TK_LIB.DCL   Version 2.0
//
//   Copyright (C) 1996-1997 by Pham Hoang Anh, HaNoi UOCE.
//      
//----------------------------------------------------------------------------
//
//   TK_LIB.dcl - Ucs presets selection dialogue.
//
//----------------------------------------------------------------------------

dcl_settings : default_dcl_settings { audit_level = 0; }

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
