// Offline SFX build. Run dotnet run --file tools/scope07.cs from the project root.
using System;
using System.IO;
using System.Runtime.InteropServices;
using static System.Math;
class Scope {
    const string Lib = @"C:\Program Files\Audacity\sndfile.dll";
    [StructLayout(LayoutKind.Sequential)] struct Info { public long frames; public int rate,channels,format,sections,seekable; }
    [DllImport(Lib)] static extern IntPtr sf_open(string path,int mode,ref Info info);
    [DllImport(Lib)] static extern long sf_write_float(IntPtr file,float[] samples,long count);
    [DllImport(Lib)] static extern long sf_read_float(IntPtr file,[Out] float[] samples,long count);
    [DllImport(Lib)] static extern int sf_close(IntPtr file);
    static void Main(){
        const int sr=44100;
        foreach(var name in new[]{"heart","breath","rough"}){
            var file="LIFELINE_07.Stratis/sfx/"+name+".ogg";
            var a=new float[(int)Round(sr*(name=="heart"?.246:1.55))];
            var rng=new Random(71);
            double slow=0,fast=0,rasp=0,peakIn=0;
            double thump(double t,double f) => t<0 || t>.104 ? 0 :
                Pow(Sin(PI*t/.104),2)*Exp(-t*18)*(Sin(2*PI*f*t)+.32*Sin(4*PI*f*t));
            for(int i=0;i<a.Length;i++){
                double t=(double)i/sr;
                double n=2*rng.NextDouble()-1;
                fast+=.082*(n-fast);slow+=.024*(fast-slow);rasp+=.21*(n-rasp);
                double env=t<.71?Pow(Sin(PI*t/.71),2):.57*Pow(Sin(PI*(t-.71)/.84),2);
                double x=name=="heart"?thump(t,82)+.72*thump(t-.134,109):
                    env*(fast-slow+(name=="rough"?.73*(rasp-slow)*(.9+.66*Sin(t*112))+.08*Sin(2*PI*197*t+2*Sin(t*26)):0));
                a[i]=(float)x; peakIn=Max(peakIn,Abs(x));
            }
            for(int i=0;i<a.Length;i++)a[i]*=(float)(.76/peakIn);
            Info info=new(){channels=1,rate=sr,format=0x200060};
            var f=sf_open(file,0x20,ref info);
            if(f==IntPtr.Zero || sf_write_float(f,a,a.Length)!=a.Length || sf_close(f)!=0) throw new IOException(file);
            info=default;
            f=sf_open(file,0x10,ref info);
            if(f==IntPtr.Zero || info.channels!=1 || info.frames!=a.Length || info.rate!=sr || sf_read_float(f,a,a.Length)!=a.Length || sf_close(f)!=0) throw new IOException(file);
            double peak=0,sum=0;
            foreach(float x in a){ peak=Max(peak,Abs(x)); sum+=x*x; }
            if(peak>=.95 || sum/a.Length<.0005) throw new IOException(file);
            Console.WriteLine($"{file} peak {peak:F2}, RMS {Sqrt(sum/a.Length):F2}");
        }
    }
}
