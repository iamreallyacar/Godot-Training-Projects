using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Cysharp.Threading.Tasks;
using Cysharp.Threading.Tasks.CompilerServices;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using UnityEngine;
using UnityEngine.Networking;

public class Net : MonoBehaviour
{
	public class ChatLog
	{
		public string name;

		public string msg;
	}

	public class BookData
	{
		public string name;

		public string msg;

		public string msg2;

		public string msg3;

		public string msg4;
	}

	public class VoteLog
	{
		public string name;

		public int count;

		public int index;

		public int time;
	}

	public class DownloadMeta
	{
		public string name;

		public string title;

		public string id;

		public string path;

		public string cat;

		public string tag;

		public string date;

		public int version;

		public bool IsValidVersion()
		{
			if (!Version.Get(version).IsBelow(EClass.core.versionMoongate))
			{
				return Version.Get(version).IsSameOrBelow(EClass.core.version);
			}
			return false;
		}
	}

	public class DownloadCahce
	{
		public Dictionary<string, string> items = new Dictionary<string, string>();
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CUploadFile_003Ed__15 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<bool> _003C_003Et__builder;

		public string path;

		public string id;

		public string name;

		public string title;

		public string cat;

		public string tag;

		public string idLang;

		public string password;

		private UnityWebRequest _003Cwww_003E5__2;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_02c1: Unknown result type (might be due to invalid IL or missing references)
			//IL_02c7: Invalid comparison between Unknown and I4
			//IL_0216: Unknown result type (might be due to invalid IL or missing references)
			//IL_021b: Unknown result type (might be due to invalid IL or missing references)
			//IL_0223: Unknown result type (might be due to invalid IL or missing references)
			//IL_01e1: Unknown result type (might be due to invalid IL or missing references)
			//IL_01e6: Unknown result type (might be due to invalid IL or missing references)
			//IL_007a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0080: Expected Obj, but got Unknown
			//IL_0240: Unknown result type (might be due to invalid IL or missing references)
			//IL_0245: Unknown result type (might be due to invalid IL or missing references)
			//IL_01fb: Unknown result type (might be due to invalid IL or missing references)
			//IL_01fd: Unknown result type (might be due to invalid IL or missing references)
			int num = _003C_003E1__state;
			bool result;
			try
			{
				if (num == 0)
				{
					goto IL_01d0;
				}
				if (!isUploading)
				{
					EClass.ui.Say("sys_uploadStart");
					FileStream fileStream = File.OpenRead(path);
					byte[] array;
					try
					{
						array = new byte[fileStream.Length];
						fileStream.Read(array, 0, (int)fileStream.Length);
					}
					finally
					{
						if (num < 0)
						{
							((IDisposable)fileStream)?.Dispose();
						}
					}
					WWWForm val = new WWWForm();
					val.AddField("mode", 1);
					val.AddField("id", id.RemoveNewline());
					val.AddField("name", name.RemoveNewline());
					val.AddField("title", title.RemoveNewline());
					val.AddField("cat", cat);
					val.AddField("tag", tag);
					val.AddField("idLang", idLang);
					val.AddField("password", password);
					val.AddField("submit", "Send");
					val.AddField("version", EClass.core.version.GetInt().ToString() ?? "");
					val.AddBinaryData("file", array, "file.z");
					isUploading = true;
					Debug.Log((object)id);
					Debug.Log((object)name);
					Debug.Log((object)title);
					Debug.Log((object)idLang);
					Debug.Log((object)password);
					Debug.Log((object)tag);
					Debug.Log((object)array.Length);
					_003Cwww_003E5__2 = UnityWebRequest.Post(urlUpload + "uploader.php", val);
					goto IL_01d0;
				}
				EClass.ui.Say("sys_uploadUploading");
				result = false;
				goto end_IL_0007;
				IL_01d0:
				try
				{
					try
					{
						UnityWebRequestAsyncOperationAwaiter val2;
						if (num != 0)
						{
							val2 = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__2.SendWebRequest());
							if (!val2.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val2;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CUploadFile_003Ed__15>(ref val2, ref this);
								return;
							}
						}
						else
						{
							val2 = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val2.GetResult();
						Debug.Log((object)((object)_003Cwww_003E5__2.result/*cast due to constrained. prefix*/).ToString());
						Debug.Log((object)((object)_003Cwww_003E5__2.downloadHandler).ToString());
						Debug.Log((object)_003Cwww_003E5__2.downloadHandler.text);
						Debug.Log((object)_003Cwww_003E5__2.downloadHandler.text.ToString());
					}
					catch (Exception ex)
					{
						EClass.ui.Say(ex.Message);
					}
					isUploading = false;
					if ((int)_003Cwww_003E5__2.result == 1)
					{
						goto end_IL_01d0;
					}
					EClass.ui.Say((_003Cwww_003E5__2.responseCode == 401) ? "sys_uploadConflict" : "sys_uploadFail");
					result = false;
					goto end_IL_0007;
					end_IL_01d0:;
				}
				finally
				{
					if (num < 0 && _003Cwww_003E5__2 != null)
					{
						((IDisposable)_003Cwww_003E5__2).Dispose();
					}
				}
				_003Cwww_003E5__2 = null;
				EClass.ui.Say("sys_uploadSuccess");
				result = true;
				end_IL_0007:;
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CDownloadFile_003Ed__17 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<FileInfo> _003C_003Et__builder;

		public DownloadMeta item;

		public string path;

		private string _003CfullPath_003E5__2;

		private DownloadCahce _003Ccaches_003E5__3;

		private UnityWebRequest _003Cwww_003E5__4;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_01a5: Unknown result type (might be due to invalid IL or missing references)
			//IL_01ab: Invalid comparison between Unknown and I4
			//IL_0101: Unknown result type (might be due to invalid IL or missing references)
			//IL_010b: Expected Obj, but got Unknown
			//IL_014f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0154: Unknown result type (might be due to invalid IL or missing references)
			//IL_015c: Unknown result type (might be due to invalid IL or missing references)
			//IL_011a: Unknown result type (might be due to invalid IL or missing references)
			//IL_011f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0134: Unknown result type (might be due to invalid IL or missing references)
			//IL_0136: Unknown result type (might be due to invalid IL or missing references)
			int num = _003C_003E1__state;
			FileInfo result;
			try
			{
				if (num == 0)
				{
					goto IL_00f2;
				}
				string text = item.id + ".z";
				_003CfullPath_003E5__2 = path + PathStringExtension.SanitizeFileName(text, '_');
				_003Ccaches_003E5__3 = IO.LoadFile<DownloadCahce>(CorePath.ZoneSaveUser + "cache.txt") ?? new DownloadCahce();
				if (!(_003Ccaches_003E5__3.items.TryGetValue(item.id) == item.date.Replace("\"", "")) || !File.Exists(_003CfullPath_003E5__2))
				{
					_003Cwww_003E5__4 = UnityWebRequest.Get(urlUpload + item.path);
					goto IL_00f2;
				}
				Debug.Log((object)("Returning Cache:" + _003CfullPath_003E5__2));
				result = new FileInfo(_003CfullPath_003E5__2);
				goto end_IL_0007;
				IL_00f2:
				try
				{
					if (num != 0)
					{
						_003Cwww_003E5__4.downloadHandler = (DownloadHandler)new DownloadHandlerFile(_003CfullPath_003E5__2);
					}
					try
					{
						UnityWebRequestAsyncOperationAwaiter val;
						if (num != 0)
						{
							val = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__4.SendWebRequest());
							if (!val.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CDownloadFile_003Ed__17>(ref val, ref this);
								return;
							}
						}
						else
						{
							val = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val.GetResult();
					}
					catch (Exception ex)
					{
						EClass.ui.Say(ex.Message);
					}
					FileInfo fileInfo = new FileInfo(_003CfullPath_003E5__2);
					if (!fileInfo.Exists || (int)_003Cwww_003E5__4.result != 1)
					{
						if (ShowNetError)
						{
							EClass.ui.Say(_003Cwww_003E5__4.error);
						}
						result = null;
					}
					else
					{
						_003Ccaches_003E5__3.items[item.id] = item.date;
						IO.SaveFile(CorePath.ZoneSaveUser + "cache.txt", _003Ccaches_003E5__3);
						result = fileInfo;
					}
				}
				finally
				{
					if (num < 0 && _003Cwww_003E5__4 != null)
					{
						((IDisposable)_003Cwww_003E5__4).Dispose();
					}
				}
				end_IL_0007:;
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003CfullPath_003E5__2 = null;
				_003Ccaches_003E5__3 = null;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003CfullPath_003E5__2 = null;
			_003Ccaches_003E5__3 = null;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CGetFileList_003Ed__18 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<List<DownloadMeta>> _003C_003Et__builder;

		public string idLang;

		private List<DownloadMeta> _003Clist_003E5__2;

		private UnityWebRequest _003Cwww_003E5__3;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_00be: Unknown result type (might be due to invalid IL or missing references)
			//IL_00c4: Invalid comparison between Unknown and I4
			//IL_007f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0084: Unknown result type (might be due to invalid IL or missing references)
			//IL_008b: Unknown result type (might be due to invalid IL or missing references)
			//IL_004c: Unknown result type (might be due to invalid IL or missing references)
			//IL_0051: Unknown result type (might be due to invalid IL or missing references)
			//IL_0065: Unknown result type (might be due to invalid IL or missing references)
			//IL_0066: Unknown result type (might be due to invalid IL or missing references)
			int num = _003C_003E1__state;
			List<DownloadMeta> result;
			try
			{
				if (num != 0)
				{
					_003Clist_003E5__2 = new List<DownloadMeta>();
					_003Cwww_003E5__3 = UnityWebRequest.Get(urlUpload + "files/" + idLang + "/index.txt");
				}
				try
				{
					try
					{
						UnityWebRequestAsyncOperationAwaiter val;
						if (num != 0)
						{
							val = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__3.SendWebRequest());
							if (!val.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CGetFileList_003Ed__18>(ref val, ref this);
								return;
							}
						}
						else
						{
							val = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val.GetResult();
					}
					catch (Exception ex)
					{
						EClass.ui.Say(ex.Message);
					}
					if ((int)_003Cwww_003E5__3.result != 1)
					{
						if (ShowNetError)
						{
							EClass.ui.Say(_003Cwww_003E5__3.error);
						}
						result = null;
					}
					else
					{
						string[] array = _003Cwww_003E5__3.downloadHandler.text.SplitNewline();
						foreach (string obj in array)
						{
							string[] array2 = obj.Split(',');
							if (obj.StartsWith("files") && array2.Length >= 7)
							{
								_003Clist_003E5__2.Add(new DownloadMeta
								{
									path = array2[0],
									id = WebUtility.HtmlDecode(array2[1]),
									name = WebUtility.HtmlDecode(array2[2]),
									title = WebUtility.HtmlDecode(array2[3]),
									cat = array2[5],
									date = array2[6].Replace("\"", ""),
									version = ((array2.Length > 8) ? array2[8].ToInt() : 0),
									tag = ((array2.Length > 9) ? array2[9] : "")
								});
							}
						}
						result = _003Clist_003E5__2;
					}
				}
				finally
				{
					if (num < 0 && _003Cwww_003E5__3 != null)
					{
						((IDisposable)_003Cwww_003E5__3).Dispose();
					}
				}
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003Clist_003E5__2 = null;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003Clist_003E5__2 = null;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CSendVote_003Ed__19 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<bool> _003C_003Et__builder;

		public int id;

		public string idLang;

		private UnityWebRequest _003Cwww_003E5__2;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_0017: Unknown result type (might be due to invalid IL or missing references)
			//IL_001d: Expected Obj, but got Unknown
			//IL_00ba: Unknown result type (might be due to invalid IL or missing references)
			//IL_00bf: Unknown result type (might be due to invalid IL or missing references)
			//IL_00c6: Unknown result type (might be due to invalid IL or missing references)
			//IL_0087: Unknown result type (might be due to invalid IL or missing references)
			//IL_008c: Unknown result type (might be due to invalid IL or missing references)
			//IL_00e3: Unknown result type (might be due to invalid IL or missing references)
			//IL_00e9: Invalid comparison between Unknown and I4
			//IL_00a0: Unknown result type (might be due to invalid IL or missing references)
			//IL_00a1: Unknown result type (might be due to invalid IL or missing references)
			//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
			//IL_00f7: Invalid comparison between Unknown and I4
			int num = _003C_003E1__state;
			bool result;
			try
			{
				try
				{
					if (num != 0)
					{
						Debug.Log((object)"Start Sending Vote:");
						WWWForm val = new WWWForm();
						val.AddField("vote", id.ToString() ?? "");
						val.AddField("idLang", idLang);
						val.AddField("submit", "Send");
						_003Cwww_003E5__2 = UnityWebRequest.Post(urlVote + "vote.php", val);
					}
					try
					{
						UnityWebRequestAsyncOperationAwaiter val2;
						if (num != 0)
						{
							val2 = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__2.SendWebRequest());
							if (!val2.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val2;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CSendVote_003Ed__19>(ref val2, ref this);
								return;
							}
						}
						else
						{
							val2 = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val2.GetResult();
						if ((int)_003Cwww_003E5__2.result == 2 || (int)_003Cwww_003E5__2.result == 3)
						{
							if (ShowNetError)
							{
								EClass.ui.Say(_003Cwww_003E5__2.error);
							}
							result = false;
						}
						else
						{
							Debug.Log((object)_003Cwww_003E5__2.downloadHandler.text);
							result = true;
						}
					}
					finally
					{
						if (num < 0 && _003Cwww_003E5__2 != null)
						{
							((IDisposable)_003Cwww_003E5__2).Dispose();
						}
					}
				}
				catch
				{
					result = true;
				}
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CGetVote_003Ed__20 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<List<VoteLog>> _003C_003Et__builder;

		public string idLang;

		private List<VoteLog> _003Clist_003E5__2;

		private UnityWebRequest _003Cwww_003E5__3;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_0082: Unknown result type (might be due to invalid IL or missing references)
			//IL_0087: Unknown result type (might be due to invalid IL or missing references)
			//IL_008e: Unknown result type (might be due to invalid IL or missing references)
			//IL_004f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0054: Unknown result type (might be due to invalid IL or missing references)
			//IL_00ab: Unknown result type (might be due to invalid IL or missing references)
			//IL_00b1: Invalid comparison between Unknown and I4
			//IL_0068: Unknown result type (might be due to invalid IL or missing references)
			//IL_0069: Unknown result type (might be due to invalid IL or missing references)
			//IL_00b9: Unknown result type (might be due to invalid IL or missing references)
			//IL_00bf: Invalid comparison between Unknown and I4
			int num = _003C_003E1__state;
			List<VoteLog> result;
			try
			{
				if (num != 0)
				{
					_003Clist_003E5__2 = new List<VoteLog>();
				}
				try
				{
					if (num != 0)
					{
						string text = string.Format(urlVote + "logs/data_{0}.txt", idLang);
						_003Cwww_003E5__3 = UnityWebRequest.Get(text);
					}
					try
					{
						UnityWebRequestAsyncOperationAwaiter val;
						if (num != 0)
						{
							val = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__3.SendWebRequest());
							if (!val.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CGetVote_003Ed__20>(ref val, ref this);
								return;
							}
						}
						else
						{
							val = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val.GetResult();
						if ((int)_003Cwww_003E5__3.result == 2 || (int)_003Cwww_003E5__3.result == 3)
						{
							if (ShowNetError)
							{
								EClass.ui.Say(_003Cwww_003E5__3.error);
							}
						}
						else
						{
							StringReader stringReader = new StringReader(_003Cwww_003E5__3.downloadHandler.text);
							int num2 = 0;
							for (string text2 = stringReader.ReadLine(); text2 != null; text2 = stringReader.ReadLine())
							{
								string[] array = text2.Split(',');
								if (num2 == 0)
								{
									_003Clist_003E5__2.Add(new VoteLog
									{
										name = array[0].Replace("\"", ""),
										time = array[2].ToInt(),
										index = num2
									});
								}
								else
								{
									_003Clist_003E5__2.Add(new VoteLog
									{
										name = array[0].Replace("\"", ""),
										count = array[1].ToInt(),
										index = num2
									});
								}
								num2++;
							}
						}
						result = _003Clist_003E5__2;
					}
					finally
					{
						if (num < 0 && _003Cwww_003E5__3 != null)
						{
							((IDisposable)_003Cwww_003E5__3).Dispose();
						}
					}
				}
				catch
				{
					result = _003Clist_003E5__2;
				}
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003Clist_003E5__2 = null;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003Clist_003E5__2 = null;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CSendChat_003Ed__21 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<bool> _003C_003Et__builder;

		public string idLang;

		public string name;

		public string msg;

		public ChatCategory cat;

		private UnityWebRequest _003Cwww_003E5__2;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_007d: Unknown result type (might be due to invalid IL or missing references)
			//IL_0083: Expected Obj, but got Unknown
			//IL_0143: Unknown result type (might be due to invalid IL or missing references)
			//IL_0148: Unknown result type (might be due to invalid IL or missing references)
			//IL_014f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0110: Unknown result type (might be due to invalid IL or missing references)
			//IL_0115: Unknown result type (might be due to invalid IL or missing references)
			//IL_016c: Unknown result type (might be due to invalid IL or missing references)
			//IL_0172: Invalid comparison between Unknown and I4
			//IL_0129: Unknown result type (might be due to invalid IL or missing references)
			//IL_012a: Unknown result type (might be due to invalid IL or missing references)
			//IL_017a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0180: Invalid comparison between Unknown and I4
			int num = _003C_003E1__state;
			bool result;
			try
			{
				if (num == 0)
				{
					goto IL_0056;
				}
				if (EClass.core.version.demo)
				{
					result = false;
				}
				else
				{
					if (EClass.core.config.net.enable && EClass.core.config.net.sendEvent)
					{
						goto IL_0056;
					}
					result = false;
				}
				goto end_IL_0007;
				IL_0056:
				try
				{
					WWWForm val = default;
					if (num != 0)
					{
						if (EClass.debug.enable)
						{
							idLang = "DEBUG";
						}
						Debug.Log((object)"Start Sending Text:");
						val = new WWWForm();
						val.AddField("submit", "Send");
						val.AddField("name", name);
						val.AddField("msg", msg);
						val.AddField("cat", cat.ToString());
						val.AddField("idLang", idLang);
					}
					try
					{
						if (num != 0)
						{
							_003Cwww_003E5__2 = UnityWebRequest.Post(urlChat + "chat.php", val);
						}
						try
						{
							UnityWebRequestAsyncOperationAwaiter val2;
							if (num != 0)
							{
								val2 = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__2.SendWebRequest());
								if (!val2.IsCompleted)
								{
									num = (_003C_003E1__state = 0);
									_003C_003Eu__1 = val2;
									_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CSendChat_003Ed__21>(ref val2, ref this);
									return;
								}
							}
							else
							{
								val2 = _003C_003Eu__1;
								_003C_003Eu__1 = default;
								num = (_003C_003E1__state = -1);
							}
							val2.GetResult();
							if ((int)_003Cwww_003E5__2.result == 2 || (int)_003Cwww_003E5__2.result == 3)
							{
								if (ShowNetError)
								{
									EClass.ui.Say(_003Cwww_003E5__2.error);
								}
								result = false;
							}
							else
							{
								Debug.Log((object)_003Cwww_003E5__2.downloadHandler.text);
								result = true;
							}
						}
						finally
						{
							if (num < 0 && _003Cwww_003E5__2 != null)
							{
								((IDisposable)_003Cwww_003E5__2).Dispose();
							}
						}
					}
					catch
					{
						goto IL_01dc;
					}
				}
				catch
				{
					goto IL_01dc;
				}
				goto end_IL_0007;
				IL_01dc:
				result = false;
				end_IL_0007:;
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CGetChat_003Ed__22 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<List<ChatLog>> _003C_003Et__builder;

		public string idLang;

		private List<ChatLog> _003Clist_003E5__2;

		private UnityWebRequest _003Cwww_003E5__3;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_0099: Unknown result type (might be due to invalid IL or missing references)
			//IL_009e: Unknown result type (might be due to invalid IL or missing references)
			//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
			//IL_0066: Unknown result type (might be due to invalid IL or missing references)
			//IL_006b: Unknown result type (might be due to invalid IL or missing references)
			//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
			//IL_00c8: Invalid comparison between Unknown and I4
			//IL_007f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0080: Unknown result type (might be due to invalid IL or missing references)
			//IL_00d0: Unknown result type (might be due to invalid IL or missing references)
			//IL_00d6: Invalid comparison between Unknown and I4
			//IL_00fe: Unknown result type (might be due to invalid IL or missing references)
			int num = _003C_003E1__state;
			List<ChatLog> result;
			try
			{
				if (num != 0)
				{
					_003Clist_003E5__2 = new List<ChatLog>();
				}
				try
				{
					if (num != 0)
					{
						if (EClass.debug.enable)
						{
							idLang = "DEBUG";
						}
						string text = string.Format(urlChat + "logs/all_{0}.json", idLang);
						_003Cwww_003E5__3 = UnityWebRequest.Get(text);
					}
					try
					{
						UnityWebRequestAsyncOperationAwaiter val;
						if (num != 0)
						{
							val = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__3.SendWebRequest());
							if (!val.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CGetChat_003Ed__22>(ref val, ref this);
								return;
							}
						}
						else
						{
							val = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val.GetResult();
						if ((int)_003Cwww_003E5__3.result == 2 || (int)_003Cwww_003E5__3.result == 3)
						{
							result = null;
						}
						else
						{
							Debug.Log((object)"Download Chat Logs: Success");
							IEnumerator<JToken> enumerator = ((JArray)JsonConvert.DeserializeObject(_003Cwww_003E5__3.downloadHandler.text)).GetEnumerator();
							try
							{
								while (enumerator.MoveNext())
								{
									JToken current = enumerator.Current;
									_003Clist_003E5__2.Add(current.ToObject<ChatLog>());
								}
							}
							finally
							{
								if (num < 0)
								{
									enumerator?.Dispose();
								}
							}
							List<ChatLog>.Enumerator enumerator2 = _003Clist_003E5__2.GetEnumerator();
							try
							{
								while (enumerator2.MoveNext())
								{
									ChatLog current2 = enumerator2.Current;
									current2.msg = WebUtility.HtmlDecode(current2.msg).Replace("\n", "").Replace("\r", "")
										.ToTitleCase();
								}
							}
							finally
							{
								if (num < 0)
								{
									((IDisposable)enumerator2/*cast due to constrained. prefix*/).Dispose();
								}
							}
							_003Clist_003E5__2.Reverse();
							result = _003Clist_003E5__2;
						}
					}
					finally
					{
						if (num < 0 && _003Cwww_003E5__3 != null)
						{
							((IDisposable)_003Cwww_003E5__3).Dispose();
						}
					}
				}
				catch
				{
					result = _003Clist_003E5__2;
				}
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003Clist_003E5__2 = null;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003Clist_003E5__2 = null;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CSendBook_003Ed__23 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<bool> _003C_003Et__builder;

		public string idLang;

		public string name;

		public string msg;

		public BookCategory cat;

		public string msg2;

		public string msg3;

		public string msg4;

		private UnityWebRequest _003Cwww_003E5__2;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_004a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0050: Expected Obj, but got Unknown
			//IL_0143: Unknown result type (might be due to invalid IL or missing references)
			//IL_0148: Unknown result type (might be due to invalid IL or missing references)
			//IL_014f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0110: Unknown result type (might be due to invalid IL or missing references)
			//IL_0115: Unknown result type (might be due to invalid IL or missing references)
			//IL_016c: Unknown result type (might be due to invalid IL or missing references)
			//IL_0172: Invalid comparison between Unknown and I4
			//IL_0129: Unknown result type (might be due to invalid IL or missing references)
			//IL_012a: Unknown result type (might be due to invalid IL or missing references)
			//IL_017a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0180: Invalid comparison between Unknown and I4
			int num = _003C_003E1__state;
			bool result;
			try
			{
				if (num != 0 && EClass.core.version.demo)
				{
					result = false;
				}
				else
				{
					try
					{
						WWWForm val = default;
						if (num != 0)
						{
							if (EClass.debug.enable)
							{
								idLang = "DEBUG";
							}
							Debug.Log((object)"Start Sending Book:");
							val = new WWWForm();
							val.AddField("submit", "Send");
							val.AddField("name", name);
							val.AddField("msg", msg);
							val.AddField("cat", cat.ToString());
							val.AddField("idLang", idLang);
							val.AddField("msg2", msg2);
							val.AddField("msg3", msg3);
							val.AddField("msg4", msg4);
						}
						try
						{
							if (num != 0)
							{
								_003Cwww_003E5__2 = UnityWebRequest.Post(urlBook + "book.php", val);
							}
							try
							{
								UnityWebRequestAsyncOperationAwaiter val2;
								if (num != 0)
								{
									val2 = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__2.SendWebRequest());
									if (!val2.IsCompleted)
									{
										num = (_003C_003E1__state = 0);
										_003C_003Eu__1 = val2;
										_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CSendBook_003Ed__23>(ref val2, ref this);
										return;
									}
								}
								else
								{
									val2 = _003C_003Eu__1;
									_003C_003Eu__1 = default;
									num = (_003C_003E1__state = -1);
								}
								val2.GetResult();
								if ((int)_003Cwww_003E5__2.result == 2 || (int)_003Cwww_003E5__2.result == 3)
								{
									if (ShowNetError)
									{
										EClass.ui.Say(_003Cwww_003E5__2.error);
									}
									result = false;
								}
								else
								{
									Debug.Log((object)_003Cwww_003E5__2.downloadHandler.text);
									result = true;
								}
							}
							finally
							{
								if (num < 0 && _003Cwww_003E5__2 != null)
								{
									((IDisposable)_003Cwww_003E5__2).Dispose();
								}
							}
						}
						catch
						{
							goto IL_01dc;
						}
					}
					catch
					{
						goto IL_01dc;
					}
				}
				goto end_IL_0007;
				IL_01dc:
				result = false;
				end_IL_0007:;
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CGetBook_003Ed__24 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<List<BookData>> _003C_003Et__builder;

		public string idLang;

		private List<BookData> _003Clist_003E5__2;

		private UnityWebRequest _003Cwww_003E5__3;

		private UnityWebRequestAsyncOperationAwaiter _003C_003Eu__1;

		private void MoveNext()
		{
			//IL_0099: Unknown result type (might be due to invalid IL or missing references)
			//IL_009e: Unknown result type (might be due to invalid IL or missing references)
			//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
			//IL_0066: Unknown result type (might be due to invalid IL or missing references)
			//IL_006b: Unknown result type (might be due to invalid IL or missing references)
			//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
			//IL_00c8: Invalid comparison between Unknown and I4
			//IL_007f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0080: Unknown result type (might be due to invalid IL or missing references)
			//IL_00d0: Unknown result type (might be due to invalid IL or missing references)
			//IL_00d6: Invalid comparison between Unknown and I4
			//IL_00fe: Unknown result type (might be due to invalid IL or missing references)
			int num = _003C_003E1__state;
			List<BookData> result;
			try
			{
				if (num != 0)
				{
					_003Clist_003E5__2 = new List<BookData>();
				}
				try
				{
					if (num != 0)
					{
						if (EClass.debug.enable)
						{
							idLang = "DEBUG";
						}
						string text = string.Format(urlBook + "logs/all_{0}.json", idLang);
						_003Cwww_003E5__3 = UnityWebRequest.Get(text);
					}
					try
					{
						UnityWebRequestAsyncOperationAwaiter val;
						if (num != 0)
						{
							val = UnityAsyncExtensions.GetAwaiter(_003Cwww_003E5__3.SendWebRequest());
							if (!val.IsCompleted)
							{
								num = (_003C_003E1__state = 0);
								_003C_003Eu__1 = val;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<UnityWebRequestAsyncOperationAwaiter, _003CGetBook_003Ed__24>(ref val, ref this);
								return;
							}
						}
						else
						{
							val = _003C_003Eu__1;
							_003C_003Eu__1 = default;
							num = (_003C_003E1__state = -1);
						}
						val.GetResult();
						if ((int)_003Cwww_003E5__3.result == 2 || (int)_003Cwww_003E5__3.result == 3)
						{
							result = null;
						}
						else
						{
							Debug.Log((object)"Download Book: Success");
							IEnumerator<JToken> enumerator = ((JArray)JsonConvert.DeserializeObject(_003Cwww_003E5__3.downloadHandler.text)).GetEnumerator();
							try
							{
								while (enumerator.MoveNext())
								{
									JToken current = enumerator.Current;
									_003Clist_003E5__2.Add(current.ToObject<BookData>());
								}
							}
							finally
							{
								if (num < 0)
								{
									enumerator?.Dispose();
								}
							}
							List<BookData>.Enumerator enumerator2 = _003Clist_003E5__2.GetEnumerator();
							try
							{
								while (enumerator2.MoveNext())
								{
									BookData current2 = enumerator2.Current;
									current2.msg = current2.msg.Replace("\n", "").Replace("\r", "").Replace("&quot;", "\"")
										.ToTitleCase();
								}
							}
							finally
							{
								if (num < 0)
								{
									((IDisposable)enumerator2/*cast due to constrained. prefix*/).Dispose();
								}
							}
							_003Clist_003E5__2.Reverse();
							result = _003Clist_003E5__2;
						}
					}
					finally
					{
						if (num < 0 && _003Cwww_003E5__3 != null)
						{
							((IDisposable)_003Cwww_003E5__3).Dispose();
						}
					}
				}
				catch
				{
					result = _003Clist_003E5__2;
				}
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003Clist_003E5__2 = null;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003Clist_003E5__2 = null;
			_003C_003Et__builder.SetResult(result);
		}

		void IAsyncStateMachine.MoveNext()
		{
			//ILSpy generated this explicit interface implementation from .override directive in MoveNext
			this.MoveNext();
		}

		[DebuggerHidden]
		private void SetStateMachine(IAsyncStateMachine stateMachine)
		{
			_003C_003Et__builder.SetStateMachine(stateMachine);
		}

		void IAsyncStateMachine.SetStateMachine(IAsyncStateMachine stateMachine)
		{
			//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
			this.SetStateMachine(stateMachine);
		}
	}

	public List<ChatLog> chatList;

	public static string urlScript = "http://elin.cloudfree.jp/script/";

	public static string urlBook = urlScript + "book/";

	public static string urlChat = urlScript + "chat/";

	public static string urlVote = urlScript + "vote/";

	public static string urlUpload = urlScript + "uploader/";

	public static bool isUploading;

	public static bool ShowNetError
	{
		get
		{
			if (!EClass.core.config.test.showNetError)
			{
				return EClass.debug.enable;
			}
			return true;
		}
	}

	public void ShowVote(string logs)
	{
		StringReader stringReader = new StringReader(logs);
		for (string text = stringReader.ReadLine(); text != null; text = stringReader.ReadLine())
		{
			Debug.Log((object)text);
		}
	}

	public void ShowChat(string logs)
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		foreach (JToken item in (JArray)JsonConvert.DeserializeObject(logs))
		{
			ChatLog chatLog = item.ToObject<ChatLog>();
			Debug.Log((object)(chatLog.name + "/" + chatLog.msg));
		}
	}

	[AsyncStateMachine(typeof(_003CUploadFile_003Ed__15))]
	public static UniTask<bool> UploadFile(string id, string password, string name, string title, string path, string idLang, string cat = "Home", string tag = "")
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_006d: Unknown result type (might be due to invalid IL or missing references)
		_003CUploadFile_003Ed__15 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<bool>.Create();
		obj.id = id;
		obj.password = password;
		obj.name = name;
		obj.title = title;
		obj.path = path;
		obj.idLang = idLang;
		obj.cat = cat;
		obj.tag = tag;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CUploadFile_003Ed__15>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CDownloadFile_003Ed__17))]
	public static UniTask<FileInfo> DownloadFile(DownloadMeta item, string path, string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		_003CDownloadFile_003Ed__17 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<FileInfo>.Create();
		obj.item = item;
		obj.path = path;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CDownloadFile_003Ed__17>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CGetFileList_003Ed__18))]
	public static UniTask<List<DownloadMeta>> GetFileList(string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		_003CGetFileList_003Ed__18 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<List<DownloadMeta>>.Create();
		obj.idLang = idLang;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CGetFileList_003Ed__18>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CSendVote_003Ed__19))]
	public static UniTask<bool> SendVote(int id, string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		_003CSendVote_003Ed__19 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<bool>.Create();
		obj.id = id;
		obj.idLang = idLang;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CSendVote_003Ed__19>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CGetVote_003Ed__20))]
	public static UniTask<List<VoteLog>> GetVote(string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		_003CGetVote_003Ed__20 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<List<VoteLog>>.Create();
		obj.idLang = idLang;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CGetVote_003Ed__20>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CSendChat_003Ed__21))]
	public static UniTask<bool> SendChat(string name, string msg, ChatCategory cat, string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0049: Unknown result type (might be due to invalid IL or missing references)
		_003CSendChat_003Ed__21 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<bool>.Create();
		obj.name = name;
		obj.msg = msg;
		obj.cat = cat;
		obj.idLang = idLang;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CSendChat_003Ed__21>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CGetChat_003Ed__22))]
	public static UniTask<List<ChatLog>> GetChat(ChatCategory cat, string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		_003CGetChat_003Ed__22 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<List<ChatLog>>.Create();
		obj.idLang = idLang;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CGetChat_003Ed__22>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CSendBook_003Ed__23))]
	public static UniTask<bool> SendBook(string name, string msg, BookCategory cat, string idLang, string msg2, string msg3, string msg4)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		_003CSendBook_003Ed__23 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<bool>.Create();
		obj.name = name;
		obj.msg = msg;
		obj.cat = cat;
		obj.idLang = idLang;
		obj.msg2 = msg2;
		obj.msg3 = msg3;
		obj.msg4 = msg4;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CSendBook_003Ed__23>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	[AsyncStateMachine(typeof(_003CGetBook_003Ed__24))]
	public static UniTask<List<BookData>> GetBook(BookCategory cat, string idLang)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		_003CGetBook_003Ed__24 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<List<BookData>>.Create();
		obj.idLang = idLang;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CGetBook_003Ed__24>(ref obj);
		return obj._003C_003Et__builder.Task;
	}
}
