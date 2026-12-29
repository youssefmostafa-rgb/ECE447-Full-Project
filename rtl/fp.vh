// Finite normalized binary32 subset. Truncate toward zero, flush tiny
// operands/results to +0, saturate overflow. No real-number primitives.
function [31:0] fp_calc;
 input [31:0] x,y;
 input multiply;
 reg [31:0] big,small_op;
 reg [47:0] product;
 reg [55:0] large_m,small_m,magnitude;
 reg sign;
 integer expn,delta,n;
 begin
   big=(x[30:0]>=y[30:0]) ? x : y;
   small_op=(x[30:0]>=y[30:0]) ? y : x;
   expn={24'd0,big[30:23]}; sign=big[31];
   magnitude=0;
   if (multiply) begin
     sign=x[31]^y[31];
     product={1'b1,x[22:0]}*{1'b1,y[22:0]};
     expn={24'd0,x[30:23]}; expn=expn+{24'd0,y[30:23]}-127;
     if (product[47]) begin
       magnitude={2'b0,product,6'b0}; expn=expn+1;
     end else magnitude={1'b0,product,7'b0};
     if (x[30:23]==0 || y[30:23]==0) magnitude=0;
   end else if (expn!=0) begin
     large_m={3'b001,big[22:0],30'b0};
     delta=expn-{24'd0,small_op[30:23]};
     small_m={3'b001,small_op[22:0],30'b0};
     if (small_op[30:23]==0) small_m=0;
     else if (delta>30) small_m=1;
     else small_m=small_m>>delta;
     magnitude=(big[31]==small_op[31]) ? large_m+small_m : large_m-small_m;
     if (magnitude[54]) begin magnitude=magnitude>>1; expn=expn+1; end
     for (n=0;n<24;n=n+1)
       if (!magnitude[53]) begin magnitude=magnitude<<1; expn=expn-1; end
   end
   if (magnitude==0 || expn<=0) fp_calc=0;
   else if (expn>=255) fp_calc={sign,8'hfe,23'h7fffff};
   else fp_calc={sign,expn[7:0],magnitude[52:30]};
 end
endfunction
