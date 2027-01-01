// Offline SFX build. Run dotnet run --file tools/instructor.cs from the project root.
using System;
using System.IO;
using System.Runtime.InteropServices;
using static System.Math;
class Instructor {
    const string Lib = @"C:\Program Files\Audacity\sndfile.dll";
    [StructLayout(LayoutKind.Sequential)] struct Info { public long frames; public int rate,channels,format,sections,seekable; }
    [DllImport(Lib)] static extern IntPtr sf_open(string path,int mode,ref Info info);
    [DllImport(Lib)] static extern long sf_write_float(IntPtr file,float[] samples,long count);
    [DllImport(Lib)] static extern long sf_read_float(IntPtr file,[Out] float[] samples,long count);
    [DllImport(Lib)] static extern int sf_close(IntPtr file);
    static void Main(){
        const int sr=44100;
        foreach(bool complete in new[]{false,true}){
            var file="showcase/"+(complete?"step_done":"step_new")+".ogg";
            var a=new float[(int)Round(sr*(complete?.295:.165))];
            // Soft, distinct interface sounds. Taper both ends to avoid clicks.
            double hit(double t,double duration,double frequency){
                if(t<0 || t>=duration)return 0;
                double p=2*PI*frequency*t;
                double env=(1-Exp(-600*t))*Exp(-4*t/duration)*Min(1,(duration-t)*170);
                return env*(Sin(p)+.29*Sin(2.03*p)+.09*Sin(3.21*p));
            }
            double peakIn=0;
            for(int i=0;i<a.Length;i++){
                double t=(double)i/sr;
                double x=complete?(.77*hit(t,.124,640)+hit(t-.108,.185,960)):hit(t,.162,490);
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

