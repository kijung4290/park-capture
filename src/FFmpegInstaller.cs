using System;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Security.Cryptography;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace ParkCapture
{
    internal static class FFmpegInstaller
    {
        internal static readonly string Target = Path.Combine(Program.DataDir, "tools", "ffmpeg.exe");
        const string Url = "https://github.com/GyanD/codexffmpeg/releases/download/9.1/ffmpeg-9.1-essentials_build.zip";
        const string Digest = "B9BBBB3ACECE000CBEEC994F856649354E52C773807841E78908374B24D658FD";

        internal static void Extract(string zip, string target)
        {
            string temp = target + "." + Guid.NewGuid().ToString("N");
            try
            {
                using (var stream = File.OpenRead(zip))
                using (var hash = SHA256.Create())
                {
                    if (BitConverter.ToString(hash.ComputeHash(stream)).Replace("-", "") != Digest)
                        throw new InvalidDataException(Words.T("다운로드 파일 검증 실패", "Download verification failed"));
                    stream.Position = 0;
                    using (var archive = new ZipArchive(stream))
                        archive.GetEntry("ffmpeg-9.1-essentials_build/bin/ffmpeg.exe").ExtractToFile(temp);
                }
                File.Move(temp, target);
            }
            finally { File.Delete(temp); }
        }

        internal static string Ensure(Form owner, Settings settings)
        {
            string found = Video.FindFFmpeg(settings);
            if (found != null) return found;
            if (!Environment.Is64BitOperatingSystem)
            {
                MessageBox.Show(owner, Video.MissingMessage);
                return null;
            }
            string question = Words.T("녹화와 영상 편집에 필요한 FFmpeg를 설치할까요?\nGitHub에서 Gyan의 FFmpeg 9.1 Essentials(약 114 MB)를 내려받아 현재 사용자 전용으로 설치합니다.\n이미 설치했다면 ‘아니요’를 누르고 설정에서 경로를 지정하세요.",
                "Install FFmpeg for recording and video editing?\nDownload Gyan's FFmpeg 9.1 Essentials (114 MB) from GitHub for this user.\nChoose No to set an existing path in Settings.");
            if (MessageBox.Show(owner, question, "FFmpeg", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return null;

            using (var client = new WebClient())
            using (var dialog = new Form { Text = "FFmpeg", ClientSize = new Size(380, 90), FormBorderStyle = FormBorderStyle.FixedDialog, StartPosition = FormStartPosition.CenterScreen, MaximizeBox = false, MinimizeBox = false })
            {
                var progress = new ProgressBar { Bounds = new Rectangle(20, 34, 340, 22) };
                dialog.Controls.Add(progress);
                bool done = false, canceled = false;
                dialog.FormClosing += delegate(object sender, FormClosingEventArgs e) {
                    if (!done) { e.Cancel = true; canceled = true; client.CancelAsync(); }
                };
                client.DownloadProgressChanged += delegate(object sender, DownloadProgressChangedEventArgs e) {
                    progress.Value = e.ProgressPercentage;
                };
                dialog.Shown += async delegate {
                    try
                    {
                        Directory.CreateDirectory(Path.GetDirectoryName(Target));
                        string zip = Target + "." + Guid.NewGuid().ToString("N") + ".zip";
                        try
                        {
                            await client.DownloadFileTaskAsync(new Uri(Url), zip);
                            if (canceled) return;
                            dialog.ControlBox = false;
                            dialog.Text = Words.T("FFmpeg 검증 및 설치 중", "Verifying and installing FFmpeg");
                            await Task.Run(() => Extract(zip, Target));
                        }
                        finally { File.Delete(zip); }
                    }
                    catch (Exception ex)
                    {
                        if (!canceled) MessageBox.Show(dialog, ex.Message + "\n\n" + Video.MissingMessage, "FFmpeg");
                    }
                    finally { done = true; dialog.Close(); }
                };
                dialog.ShowDialog(owner);
                return canceled ? null : Video.FindFFmpeg(settings);
            }
        }
    }
}
