typedef struct packed{
    logic [3:0] in1,in2,in3;
    logic [2:0] w00,w01,w02,w10,w11,w12;
} transaction;
class Generator;

    mailbox #(transaction) gen2drv;

    function new(input mailbox #(transaction) gen2drv);
        this.gen2drv=gen2drv;
    endfunction


    task run();
        int fd; int status;
        fd=$fopen("test_vectors.txt","r");
        if (fd==0) $fatal(1,"could not open file");
        while (!$feof(fd)) begin
            transaction tr;
            status=$fscanf(fd,"%h %h %h\n %h %h %h %h %h %h\n",tr.in1,tr.in2,
            tr.in3,tr.w00,tr.w01,tr.w02,tr.w10,tr.w11,tr.w12);
            if (status==9) begin
                gen2drv.put(tr);
            end
        end
        $fclose(fd);
    endtask
endclass
