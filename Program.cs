using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Net;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text;
using System.Threading;
using System.Web.Script.Serialization;
using System.Windows.Forms;
using CefSharp;
using CefSharp.WinForms;

namespace ClientsApp
{
    // ===================== التخزين =====================
    static class Store
    {
        public static string Dir, DataFile, BakFile, BackDir;
        public static bool Fallback;
        static DateTime lastBak = DateTime.MinValue;
        static readonly object Lk = new object();

        public static void Init()
        {
            string d = AppDomain.CurrentDomain.BaseDirectory;
            if (!CanWrite(d))
            {
                d = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "ClientsLedger");
                try { Directory.CreateDirectory(d); } catch { }
                Fallback = true;
            }
            Dir = d;
            DataFile = Path.Combine(d, "clients-data.json");
            BakFile = Path.Combine(d, "clients-data.bak");
            BackDir = Path.Combine(d, "backups");
        }

        static bool CanWrite(string d)
        {
            try
            {
                string p = Path.Combine(d, "~w" + Guid.NewGuid().ToString("N") + ".tmp");
                File.WriteAllText(p, "x"); File.Delete(p); return true;
            }
            catch { return false; }
        }

        static string Read(string p)
        {
            try { return File.ReadAllText(p, Encoding.UTF8); } catch { return null; }
        }

        public static bool Valid(string t)
        {
            if (t == null || t.Trim().Length == 0) return false;
            try
            {
                JavaScriptSerializer js = new JavaScriptSerializer();
                js.MaxJsonLength = int.MaxValue; js.RecursionLimit = 200;
                Dictionary<string, object> d = js.DeserializeObject(t) as Dictionary<string, object>;
                return d != null && (d.ContainsKey("sheets") || d.ContainsKey("cells"));
            }
            catch { return false; }
        }

        public static string Load(out bool corrupt)
        {
            lock (Lk)
            {
                corrupt = false;
                string main = File.Exists(DataFile) ? Read(DataFile) : null;
                string bak = File.Exists(BakFile) ? Read(BakFile) : null;
                if (main != null && main.Trim().Length > 0)
                {
                    if (Valid(main))
                    {
                        try { File.Copy(DataFile, BakFile, true); lastBak = DateTime.Now; } catch { }
                        return main;
                    }
                    if (Valid(bak))
                    {
                        try { File.Copy(DataFile, Path.Combine(Dir, "clients-data.corrupt-" + DateTime.Now.ToString("yyyyMMdd-HHmmss") + ".json"), true); } catch { }
                        try { File.WriteAllText(DataFile, bak, new UTF8Encoding(false)); } catch { }
                        return bak;
                    }
                    corrupt = true;
                    return main;
                }
                if (Valid(bak))
                {
                    try { File.WriteAllText(DataFile, bak, new UTF8Encoding(false)); } catch { }
                    return bak;
                }
                return "";
            }
        }

        public static bool Save(string json)
        {
            if (!Valid(json)) return false;
            lock (Lk)
            {
                try
                {
                    string tmp = DataFile + ".tmp";
                    File.WriteAllText(tmp, json, new UTF8Encoding(false));
                    if (File.Exists(DataFile))
                    {
                        if ((DateTime.Now - lastBak).TotalMinutes >= 5)
                        {
                            try
                            {
                                if (Valid(Read(DataFile))) { File.Copy(DataFile, BakFile, true); lastBak = DateTime.Now; }
                            }
                            catch { }
                        }
                        File.Replace(tmp, DataFile, null);
                    }
                    else File.Move(tmp, DataFile);
                    DailyCopy(json);
                    return true;
                }
                catch { return false; }
            }
        }

        static void DailyCopy(string json)
        {
            try
            {
                Directory.CreateDirectory(BackDir);
                string f = Path.Combine(BackDir, "clients-" + DateTime.Now.ToString("yyyyMMdd") + ".json");
                File.WriteAllText(f, json, new UTF8Encoding(false));
                string[] all = Directory.GetFiles(BackDir, "clients-*.json");
                Array.Sort(all);
                for (int i = 0; i < all.Length - 30; i++) { try { File.Delete(all[i]); } catch { } }
            }
            catch { }
        }
    }

    // ===================== السيرفر المحلي (داخل الجهاز فقط) =====================
    class Server
    {
        HttpListener L; string html; public int Port;

        public bool Start(int port)
        {
            try
            {
                html = Embedded("index.html");
                if (html == null) return false;
                Port = port;
                L = new HttpListener();
                L.Prefixes.Add("http://127.0.0.1:" + port + "/");
                L.Start();
                Thread t = new Thread(Loop); t.IsBackground = true; t.Start();
                return true;
            }
            catch { return false; }
        }

        static string Embedded(string name)
        {
            try
            {
                using (Stream st = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
                using (StreamReader r = new StreamReader(st, Encoding.UTF8)) return r.ReadToEnd();
            }
            catch { return null; }
        }

        void Loop()
        {
            while (L.IsListening)
            {
                HttpListenerContext c;
                try { c = L.GetContext(); } catch { break; }
                try { Handle(c); }
                catch { try { c.Response.StatusCode = 500; c.Response.Close(); } catch { } }
            }
        }

        void Send(HttpListenerContext c, int code, string type, string body)
        {
            byte[] b = Encoding.UTF8.GetBytes(body);
            c.Response.StatusCode = code;
            c.Response.ContentType = type + "; charset=utf-8";
            c.Response.AddHeader("Cache-Control", "no-store");
            c.Response.ContentLength64 = b.Length;
            c.Response.OutputStream.Write(b, 0, b.Length);
            c.Response.Close();
        }

        void Handle(HttpListenerContext c)
        {
            string host = "127.0.0.1:" + Port;
            string h = c.Request.Headers["Host"];
            if (h != host) { Send(c, 403, "text/plain", "forbidden"); return; }
            string path = c.Request.Url.AbsolutePath, m = c.Request.HttpMethod;
            if (path == "/data")
            {
                if (m == "GET")
                {
                    bool corrupt;
                    string t = Store.Load(out corrupt);
                    Send(c, 200, "application/json", t);
                }
                else if (m == "POST")
                {
                    string org = c.Request.Headers["Origin"];
                    if (!string.IsNullOrEmpty(org) && org != "http://" + host) { Send(c, 403, "text/plain", "forbidden"); return; }
                    string body;
                    using (StreamReader r = new StreamReader(c.Request.InputStream, Encoding.UTF8)) body = r.ReadToEnd();
                    bool ok = Store.Save(body);
                    Send(c, ok ? 200 : 400, "text/plain", ok ? "ok" : "bad");
                }
                else Send(c, 405, "text/plain", "no");
            }
            else if (path == "/" || path == "/index.html") Send(c, 200, "text/html", html);
            else Send(c, 404, "text/plain", "not found");
        }
    }

    // ===================== حفظ الملفات التي ينزلها المحرك (نسخة احتياطية) =====================
    class DlHandler : IDownloadHandler
    {
        public bool CanDownload(IWebBrowser chromiumWebBrowser, IBrowser browser, string url, string requestMethod)
        {
            return true;
        }

        public void OnBeforeDownload(IWebBrowser chromiumWebBrowser, IBrowser browser, DownloadItem downloadItem, IBeforeDownloadCallback callback)
        {
            if (callback.IsDisposed) return;
            string name = string.IsNullOrEmpty(downloadItem.SuggestedFileName) ? "clients-backup.json" : downloadItem.SuggestedFileName;
            string p = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), name);
            using (callback) { callback.Continue(p, true); }
        }

        public void OnDownloadUpdated(IWebBrowser chromiumWebBrowser, IBrowser browser, DownloadItem downloadItem, IDownloadItemCallback callback)
        {
        }
    }

    // ===================== النافذة الرئيسية =====================
    class BrowserForm : Form
    {
        ChromiumWebBrowser br; bool closing;

        public BrowserForm(string url)
        {
            Text = "جدول الزبائن";
            WindowState = FormWindowState.Maximized; MinimumSize = new Size(760, 480);
            br = new ChromiumWebBrowser(url);
            br.Dock = DockStyle.Fill;
            br.DownloadHandler = new DlHandler();
            Controls.Add(br);
        }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            if (!closing)
            {
                closing = true; e.Cancel = true;
                try { br.GetMainFrame().ExecuteJavaScriptAsync("try{if(typeof PEND!=='undefined'&&PEND)fsFlush();}catch(e){}"); } catch { }
                System.Windows.Forms.Timer t = new System.Windows.Forms.Timer();
                t.Interval = 700;
                t.Tick += delegate(object o, EventArgs ev) { t.Stop(); Close(); };
                t.Start();
                return;
            }
            base.OnFormClosing(e);
        }
    }

    static class Program
    {
        const int PORT = 47615;

        [STAThread]
        static void Main()
        {
            bool created;
            Mutex m = new Mutex(true, "ClientsLedgerApp_Single_v3", out created);
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            if (!created)
            {
                MessageBox.Show("البرنامج مفتوح من قبل.", "جدول الزبائن");
                return;
            }
            Store.Init();
            Server s = new Server();
            if (!s.Start(PORT))
            {
                MessageBox.Show("تعذر تشغيل البرنامج (المنفذ مشغول أو ملف ناقص).", "جدول الزبائن", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (Store.Fallback)
                MessageBox.Show("تعذر الكتابة بجانب البرنامج، لذلك تُحفظ البيانات هنا:\n" + Store.DataFile, "جدول الزبائن");
            try { RunUi("http://127.0.0.1:" + PORT + "/"); }
            catch (Exception ex)
            {
                MessageBox.Show("تعذر تشغيل محرك العرض:\n" + ex.Message, "جدول الزبائن", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            GC.KeepAlive(m);
        }

        [MethodImpl(MethodImplOptions.NoInlining)]
        static void RunUi(string url)
        {
            CefSharpSettings.SubprocessExitIfParentProcessClosed = true;
            CefSettings st = new CefSettings();
            st.CachePath = Path.Combine(Store.Dir, "browser-profile");
            st.LogSeverity = LogSeverity.Disable;
            st.CefCommandLineArgs.Add("disable-gpu", "1");
            st.CefCommandLineArgs.Add("disable-gpu-compositing", "1");
            if (!Cef.Initialize(st)) throw new Exception("Cef.Initialize failed");
            Application.Run(new BrowserForm(url));
            Cef.Shutdown();
        }
    }
}
