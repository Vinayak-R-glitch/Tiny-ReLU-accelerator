module _9bit_kogge(
    input logic [8:0] a,b,
    input logic cin,
    output logic [9:0] sum
);
logic [8:0]g,p;   //generate and propagate signals for each bit individually
always_comb begin
    for (int i=0;i<9;i++) begin
        g[i]=a[i]&b[i];
        p[i]=a[i]^b[i];
    end
end
logic g10,g21,g32,g43,g54,g65,g76,g87;
logic p10,p21,p32,p43,p54,p65,p76,p87;   //first layer
assign g10=g[1]|(g[0]&p[1]); assign g21=g[2]|(g[1]&p[2]); assign g32=g[3]|(g[2]&p[3]); assign g43=g[4]|(g[3]&p[4]);
assign g54=g[5]|(g[4]&p[5]); assign g65=g[6]|(g[5]&p[6]); assign g76=g[7]|(g[6]&p[7]); assign g87=g[8]|(g[7]&p[8]);

assign p10=p[1]&p[0]; assign p21=p[1]&p[2]; assign p32=p[3]&p[2]; assign p43=p[4]&p[3];
assign p54=p[5]&p[4]; assign p65=p[6]&p[5]; assign p76=p[7]&p[6]; assign p87=p[8]&p[7];

logic g20,g30,g41,g52,g63,g74,g85;
logic p20,p30,p41,p52,p63,p74,p85;
assign g20=g21|(g10&p21); assign g30=g32|(g10&p32); assign g41=g43|(g21&p43); assign g52=g54|(g32&p54);
assign g63=g65|(g43&p65); assign g74=g76|(g54&p76); assign g85=g87|(g65&p87);

assign p20=p21&p10; assign p30=p32&p10; assign p41=p43&p21; assign p52=p54&p32;
assign p63=p65&p43; assign p74=p76&p54; assign p85=p87&p65;

logic g40,g50,g60,g70,g81; logic p40,p50,p60,p70,p81;
assign g40=g41|(g10&p41); assign g50=g52|(g10&p52); assign g60=g63|(g20&p63);
assign g70=g74|(g30&p74); assign g81=g85|(g41&p85);

assign p40=p41&p10; assign p50=p52&p10; assign p60=p63&p20; assign p70=p74&p30; assign p81=p85&p41;

logic g80,p80; assign g80=g81|(g10&p81); assign p80=p81&p10;
logic [9:0] c_final; 
assign c_final[9]=g80|(p80&cin); assign c_final[8]=g70|(p70&cin); assign c_final[7]=g60|(p60&cin);
assign c_final[6]=g50|(p50&cin); assign c_final[5]=g40|(p40&cin); assign c_final[4]=g30|(p30&cin);
assign c_final[3]=g20|(p20&cin); assign c_final[2]=g10|(p10&cin); assign c_final[1]=g[0]|(p[0]&cin); assign c_final[0]=cin;
always_comb begin
    for (int i=0;i<9;i++) begin
        sum[i]=p[i]^c_final[i];
    end
    sum[9]=c_final[9];
end
endmodule