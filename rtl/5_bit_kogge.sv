module half_adder(
    input logic a,b,
    output logic s,c
);
assign s=a^b;
assign c=a&b;
endmodule

module full_adder(
    input logic a,b,cin,
    output logic s,cout
);
assign s=a^b^cin;
assign cout=(a&b)|(cin&(a^b));
endmodule

module _5bit_kogge(
    input logic [4:0] a,
    input logic [4:0] b,      //cin has not been added as the version being used in the multiplier desnt require it
    output logic [5:0] sum
);
logic [4:0]g,p;   //generate and propagate signals for each bit individually
always_comb begin
    for (int i=0;i<5;i++) begin
        g[i]=a[i]&b[i];
        p[i]=a[i]^b[i];
    end
end
logic g10,g21,g32,g43,g42,g31,g20,g40,g30;
logic p10,p21,p32,p43,p42,p31,p20,p40,p30;
assign g10=g[1]|(g[0]&p[1]); assign g21=g[2]|(g[1]&p[2]); assign g32=g[3]|(g[2]&p[3]); assign g43=g[4]|(g[3]&p[4]);
assign p10=p[1]&p[0]; assign p21=p[2]&p[1]; assign p32=p[3]&p[2]; assign p43=p[4]&p[3];       //first layer of kogge stone

assign g20=g[2]|(g10&p[2]); assign g31=g[3]|(g21&p[3]); assign g42=g[4]|(g32&p[4]);
assign p20=p[2]&p10; assign p31=p[3]&p21; assign p42=p[4]&p32;          //second layer kogge stone

assign g40=g42|(g20&p42); assign g30=g31|(g10&p31);
assign p40=p42&p20; assign p30=p31&p10;  //third layer

logic [5:0] c_final;  assign c_final[0]=1'b0; 
assign c_final[1]=g[0];//its actually g0|cin&p0, since cin=0 this has been ignored
assign c_final[2]=g10; assign c_final[3]=g20; assign c_final[4]=g30; assign c_final[5]=g40;  

always_comb begin
    for (int i=0;i<5;i++) begin
        sum[i]=p[i]^c_final[i];
    end
    sum[5]=c_final[5];
end
endmodule