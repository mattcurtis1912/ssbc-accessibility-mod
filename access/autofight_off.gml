// User event 2: hand control back to the human players and restore their CPU level setting.
var i;
for ( i = 0 ; i < 6 ; i += 1 )
  {
  if ( acc_af_inst [ i ] >= 0 )
    {
    if ( instance_exists ( acc_af_inst [ i ] ) )
      {
      with ( acc_af_inst [ i ] )
        {
        input_method = other.acc_af_input [ i ];
        ai = 0;
        }
      }
    acc_af_inst [ i ] = -1;
    }
  if ( acc_af_has [ i ] )
    {
    global.gs_ai [ i ] = acc_af_ai [ i ];
    acc_af_has [ i ] = 0;
    }
  }
