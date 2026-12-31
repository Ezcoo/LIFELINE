// Offline SFX build. Run dotnet run --file tools/alerts069.cs from the project root.
using System;
using System.IO;
using System.Runtime.InteropServices;
using static System.Math;
class Alerts {
    const string Lib = @"C:\Program Files\Audacity\sndfile.dll";
    [StructLayout(LayoutKind.Sequential)] struct Info { public long frames; public int rate,channels,format,sections,seekable; }
    [DllImport(Lib)] static extern IntPtr sf_open(string path,int mode,ref Info info);
    [DllImport(Lib)] static extern long sf_write_float(IntPtr file,float[] samples,long count);
    [DllImport(Lib)] static extern long sf_read_float(IntPtr file,[Out] float[] samples,long count);
    [DllImport(Lib)] static extern int sf_close(IntPtr file);
    static void Main(){
        const int sr=44100;
        foreach(var name in new[]{"oxygen","resp"})
        foreach(bool urgent in new[]{false,true}){
            var file="LIFELINE_069.Stratis/sfx/"+name+(urgent?"_critical":"_warn")+".ogg";
            var a=new float[(int)Round(sr*(urgent?1.44:0.96))];
            double hz=(name=="oxygen"?1180:680)*(urgent?1.13:1);
            var windows=new System.Collections.Generic.List<(double start,double length)>();
            void beep(double start,double length){
                windows.Add((start,length));
                int n=(int)(sr*length);
                for(int i=0;i<n;i++){
                    double t=i/(double)sr, u=t/length;
                    double env=Min(1,t/.009)*Min(1,(length-t)/.023)*(1-0.18*u);
                    double p=2*PI*hz*t;
                    a[(int)(start*sr)+i]=(float)(.6*env*(Sin(p)+.16*Sin(2*p)+.075*Sin(3*p)));
                }
            }
            int count=urgent?3:2;
            for(int j=0;j<count;j++){
                double t=.01+j*.48;
                if(name=="oxygen"){
                    beep(t,.086); beep(t+.132,.086); beep(t+.264,.086);
                } else {
                    beep(t,.204); beep(t+.274,.088);
                }
            }
            Info info=new(){channels=1,rate=sr,format=0x200060};
            var f=sf_open(file,0x20,ref info);
            if(f==IntPtr.Zero || sf_write_float(f,a,a.Length)!=a.Length || sf_close(f)!=0) throw new IOException(file);
            info=default;
            f=sf_open(file,0x10,ref info);
            if(f==IntPtr.Zero || info.channels!=1 || info.frames!=a.Length || info.rate!=sr || sf_read_float(f,a,a.Length)!=a.Length || sf_close(f)!=0) throw new IOException(file);
            double peak=0,sum=0;
            foreach(float x in a){ peak=Max(peak,Abs(x)); sum+=x*x; }
            if(peak>=.95 || sum/a.Length<.025) throw new IOException(file);
            // Check both halves of each decoded beep against its fixed carrier.
            foreach(var (start,length) in windows){
                foreach(double part in new[]{.12,.52}){
                    int first=-1,last=-1,cycles=-1;
                    for(int i=(int)((start+part*length)*sr);i<(start+(part+.32)*length)*sr;i++)
                        if(a[i-1]<0 && a[i]>=0){ if(first<0) first=i; last=i; cycles++; }
                    if(cycles<10 || Abs(sr*cycles/(double)(last-first)-hz)>hz*.01) throw new IOException("Pitch "+file);
                }
            }
            Console.WriteLine($"{windows.Count} beeps @ {hz:F1} Hz");
            Console.WriteLine($"{file} peak {peak:F2}, RMS {Sqrt(sum/a.Length):F2}");
        }
    }
}
