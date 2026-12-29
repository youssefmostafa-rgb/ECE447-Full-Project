// Check ownership independent of the issue logic. Every allocated tag
// belongs to exactly one committed mapping or one unretired destination.
integer h,slot;
reg [95:0] owned;
task check_ownership;
 begin
   if(dut.count>16 || ((dut.head+dut.count)&15)!=dut.tail)
     $fatal(1,"ROB accounting error");
   if(P==3 && `REN) begin
     owned=0;
     for(h=0;h<48;h=h+1) begin
       if(owned[dut.committed_map[h]]!==0) $fatal(1,"Duplicate committed tag");
       owned[dut.committed_map[h]]=1;
     end
     for(h=0;h<dut.count;h=h+1) begin
       slot=(dut.head+h)&15;
       if(dut.pdst[slot]!=127) begin
         if(owned[dut.pdst[slot]]!==0) $fatal(1,"Duplicate speculative tag");
         owned[dut.pdst[slot]]=1;
       end
     end
     if(owned!== ~dut.free_tags) $fatal(1,"Physical register leak");
     for(h=0;h<48;h=h+1) begin
       if(owned[dut.rat[h]]!==1) $fatal(1,"RAT references free tag");
       if(dut.redirect && dut.rat[h]!==dut.committed_map[h]) $fatal(1,"Flush map mismatch");
     end
   end
 end
endtask
