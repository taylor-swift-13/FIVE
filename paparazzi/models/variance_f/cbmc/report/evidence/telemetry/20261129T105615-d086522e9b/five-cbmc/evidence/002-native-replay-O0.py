import subprocess,time
p='/tmp/five-variance-replay-O0'
subprocess.run(['gcc','-std=c99','-O0','-fno-fast-math','-frounding-math','-ffp-contract=off','paparazzi/models/variance_f/cbmc/replay.c','-lm','-o',p],check=True)
subprocess.run([p],check=True)
time.sleep(.06)
