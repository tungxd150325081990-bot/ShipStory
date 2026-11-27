import sherpa_onnx, sys, numpy as np, subprocess
d="/tmp/sherpa-onnx-zipformer-vi-int8-2025-04-20"
import glob
def f(p): return glob.glob(d+"/"+p)[0]
rec=sherpa_onnx.OfflineRecognizer.from_transducer(encoder=f("encoder*.onnx"),decoder=f("decoder*.onnx"),joiner=f("joiner*.onnx"),tokens=d+"/tokens.txt",num_threads=2)
def nghe(path):
    raw=subprocess.run(["ffmpeg","-v","error","-i",path,"-ac","1","-ar","16000","-f","f32le","-"],capture_output=True).stdout
    x=np.frombuffer(raw,np.float32)
    s=rec.create_stream(); s.accept_waveform(16000,x); rec.decode_stream(s); return s.result.text
if __name__=="__main__":
    for p in sys.argv[1:]: print(p, "→", nghe(p))
