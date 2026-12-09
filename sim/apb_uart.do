onerror {quit -f -code 1}
log -r /*
run -all
coverage save apb_uart_rx.ucdb
set result [examine -radix decimal sim:/apb_uart_top/result_code]
quit -f -code $result
