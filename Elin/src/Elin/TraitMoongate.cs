using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Cysharp.Threading.Tasks;
using Cysharp.Threading.Tasks.CompilerServices;
using UnityEngine;

public class TraitMoongate : Trait
{
	[CompilerGenerated]
	private sealed class _003C_003Ec__DisplayClass5_0
	{
		public TraitMoongate _003C_003E4__this;

		public Net.DownloadMeta meta;

		internal bool _003CUseMoongate_003Eb__2(Zone_User z)
		{
			return z.id == meta.id;
		}
	}

	[CompilerGenerated]
	private sealed class _003C_003Ec__DisplayClass5_1
	{
		public List<Net.DownloadMeta> listOrg;

		public _003C_003Ec__DisplayClass5_0 CS_0024_003C_003E8__locals1;

		internal void _003CUseMoongate_003Eb__1(Net.DownloadMeta m)
		{
			if (!CS_0024_003C_003E8__locals1._003C_003E4__this.AllowedCat.Split(',').Contains(m.cat.IsEmpty("Home")) || (EClass.core.config.net.noAdult && m.tag.HasTag("adult")))
			{
				listOrg.Remove(m);
			}
		}
	}

	[StructLayout(LayoutKind.Auto)]
	[CompilerGenerated]
	private struct _003CUseMoongate_003Ed__5 : IAsyncStateMachine
	{
		public int _003C_003E1__state;

		public AsyncUniTaskMethodBuilder<bool> _003C_003Et__builder;

		public TraitMoongate _003C_003E4__this;

		private _003C_003Ec__DisplayClass5_1 _003C_003E8__1;

		private _003C_003Ec__DisplayClass5_0 _003C_003E8__2;

		private string _003Clang_003E5__2;

		private Awaiter<List<Net.DownloadMeta>> _003C_003Eu__1;

		private Awaiter<FileInfo> _003C_003Eu__2;

		private void MoveNext()
		{
			//IL_0145: Unknown result type (might be due to invalid IL or missing references)
			//IL_014a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0152: Unknown result type (might be due to invalid IL or missing references)
			//IL_03ae: Unknown result type (might be due to invalid IL or missing references)
			//IL_03b3: Unknown result type (might be due to invalid IL or missing references)
			//IL_03bb: Unknown result type (might be due to invalid IL or missing references)
			//IL_0107: Unknown result type (might be due to invalid IL or missing references)
			//IL_010c: Unknown result type (might be due to invalid IL or missing references)
			//IL_0110: Unknown result type (might be due to invalid IL or missing references)
			//IL_0115: Unknown result type (might be due to invalid IL or missing references)
			//IL_012a: Unknown result type (might be due to invalid IL or missing references)
			//IL_012c: Unknown result type (might be due to invalid IL or missing references)
			//IL_0370: Unknown result type (might be due to invalid IL or missing references)
			//IL_0375: Unknown result type (might be due to invalid IL or missing references)
			//IL_0379: Unknown result type (might be due to invalid IL or missing references)
			//IL_037e: Unknown result type (might be due to invalid IL or missing references)
			//IL_0393: Unknown result type (might be due to invalid IL or missing references)
			//IL_0395: Unknown result type (might be due to invalid IL or missing references)
			int num = _003C_003E1__state;
			TraitMoongate traitMoongate = _003C_003E4__this;
			bool result2;
			try
			{
				if ((uint)num > 1u)
				{
					_003C_003E8__2 = new _003C_003Ec__DisplayClass5_0();
					_003C_003E8__2._003C_003E4__this = _003C_003E4__this;
					_003Clang_003E5__2 = Lang.langCode;
					if (_003Clang_003E5__2 != "JP" && _003Clang_003E5__2 != "CN" && _003Clang_003E5__2 != "EN")
					{
						_003Clang_003E5__2 = "EN";
					}
					if (EClass.core.config.backer.filter == 0)
					{
						if (EClass.rnd(10) == 0)
						{
							_003Clang_003E5__2 = "CN";
						}
						else
						{
							_003Clang_003E5__2 = ((EClass.rnd(2) == 0) ? "JP" : "EN");
						}
					}
					Debug.Log((object)_003Clang_003E5__2);
					_003C_003E8__2.meta = null;
				}
				try
				{
					Awaiter<FileInfo> val;
					Awaiter<List<Net.DownloadMeta>> val2;
					if (num != 0)
					{
						if (num == 1)
						{
							val = _003C_003Eu__2;
							_003C_003Eu__2 = default;
							num = (_003C_003E1__state = -1);
							goto IL_03ca;
						}
						_003C_003E8__1 = new _003C_003Ec__DisplayClass5_1();
						_003C_003E8__1.CS_0024_003C_003E8__locals1 = _003C_003E8__2;
						val2 = Net.GetFileList(_003Clang_003E5__2).GetAwaiter();
						if (!val2.IsCompleted)
						{
							num = (_003C_003E1__state = 0);
							_003C_003Eu__1 = val2;
							_003C_003Et__builder.AwaitUnsafeOnCompleted<Awaiter<List<Net.DownloadMeta>>, _003CUseMoongate_003Ed__5>(ref val2, ref this);
							return;
						}
					}
					else
					{
						val2 = _003C_003Eu__1;
						_003C_003Eu__1 = default;
						num = (_003C_003E1__state = -1);
					}
					List<Net.DownloadMeta> result = val2.GetResult();
					_003C_003E8__1.listOrg = result;
					_003C_003E8__1.listOrg = _003C_003E8__1.listOrg.Where((Net.DownloadMeta m) => m.IsValidVersion()).ToList();
					_003C_003E8__1.listOrg.ForeachReverse((Net.DownloadMeta m) =>
					{
						if (!_003C_003E8__1.CS_0024_003C_003E8__locals1._003C_003E4__this.AllowedCat.Split(',').Contains(m.cat.IsEmpty("Home")) || (EClass.core.config.net.noAdult && m.tag.HasTag("adult")))
						{
							_003C_003E8__1.listOrg.Remove(m);
						}
					});
					if (_003C_003E8__1.listOrg == null || _003C_003E8__1.listOrg.Count == 0)
					{
						EClass.pc.SayNothingHappans();
						result2 = false;
					}
					else
					{
						List<MapMetaData> list = traitMoongate.ListSavedUserMap();
						IList<Net.DownloadMeta> list2 = _003C_003E8__1.listOrg.Copy();
						List<MapMetaData>.Enumerator enumerator = list.GetEnumerator();
						try
						{
							while (enumerator.MoveNext())
							{
								MapMetaData current = enumerator.Current;
								IEnumerator<Net.DownloadMeta> enumerator2 = list2.GetEnumerator();
								try
								{
									while (enumerator2.MoveNext())
									{
										Net.DownloadMeta current2 = enumerator2.Current;
										if ((current2.id == current.id && current2.version == current.version) || (EClass.core.config.net.noAdult && current2.tag.HasTag("adult")))
										{
											list2.Remove(current2);
											break;
										}
									}
								}
								finally
								{
									if (num < 0)
									{
										enumerator2?.Dispose();
									}
								}
							}
						}
						finally
						{
							if (num < 0)
							{
								((IDisposable)enumerator/*cast due to constrained. prefix*/).Dispose();
							}
						}
						Debug.Log((object)list2.Count);
						if (list2.Count == 0)
						{
							list2 = _003C_003E8__1.listOrg.Copy();
						}
						_003C_003E8__1.CS_0024_003C_003E8__locals1.meta = list2.RandomItem();
						Zone_User zone_User = EClass.game.spatials.Find((Zone_User z) => z.id == _003C_003E8__1.CS_0024_003C_003E8__locals1.meta.id);
						if (zone_User == null)
						{
							val = Net.DownloadFile(_003C_003E8__1.CS_0024_003C_003E8__locals1.meta, CorePath.ZoneSaveUser, _003Clang_003E5__2).GetAwaiter();
							if (!val.IsCompleted)
							{
								num = (_003C_003E1__state = 1);
								_003C_003Eu__2 = val;
								_003C_003Et__builder.AwaitUnsafeOnCompleted<Awaiter<FileInfo>, _003CUseMoongate_003Ed__5>(ref val, ref this);
								return;
							}
							goto IL_03ca;
						}
						traitMoongate.MoveZone(zone_User);
						result2 = true;
					}
					goto end_IL_000e;
					IL_03ca:
					FileInfo result3 = val.GetResult();
					Debug.Log((object)(_003C_003E8__1.CS_0024_003C_003E8__locals1.meta?.ToString() + "/" + _003C_003E8__1.CS_0024_003C_003E8__locals1.meta.title + _003C_003E8__1.CS_0024_003C_003E8__locals1.meta.id + "/" + _003C_003E8__1.CS_0024_003C_003E8__locals1.meta.path + "/"));
					Debug.Log((object)(result3?.ToString() + "/" + _003C_003E8__1.CS_0024_003C_003E8__locals1.meta.name + "/" + _003C_003E8__1.CS_0024_003C_003E8__locals1.meta.path));
					if (Zone.IsImportValid(result3.FullName))
					{
						Debug.Log((object)"valid");
						traitMoongate.LoadMap(Map.GetMetaData(result3.FullName));
					}
					else
					{
						Debug.Log((object)"invalid");
						EClass.pc.SayNothingHappans();
					}
					_003C_003E8__1 = null;
				}
				catch (Exception ex)
				{
					EClass.ui.Say(ex.Message);
					if (_003C_003E8__2.meta != null)
					{
						EClass.ui.Say("Invalid Usermap: " + _003C_003E8__2.meta.title + "(" + _003C_003E8__2.meta.id + ")");
					}
					result2 = false;
					goto end_IL_000e;
				}
				result2 = true;
				end_IL_000e:;
			}
			catch (Exception exception)
			{
				_003C_003E1__state = -2;
				_003C_003E8__2 = null;
				_003Clang_003E5__2 = null;
				_003C_003Et__builder.SetException(exception);
				return;
			}
			_003C_003E1__state = -2;
			_003C_003E8__2 = null;
			_003Clang_003E5__2 = null;
			_003C_003Et__builder.SetResult(result2);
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

	public UniTask<bool> test;

	public virtual string AllowedCat
	{
		get
		{
			if (!(EClass._zone is Zone_Tent))
			{
				return "Home,Dungeon,Town";
			}
			return "Tent";
		}
	}

	public override bool CanUse(Chara c)
	{
		if (EClass._zone.IsInstance || EClass._zone.dateExpire != 0 || EClass._zone.IsRegion || !owner.IsInstalled)
		{
			return false;
		}
		return true;
	}

	public override bool OnUse(Chara c)
	{
		if (EClass.core.version.demo)
		{
			Msg.SayNothingHappen();
			return false;
		}
		Core.TryWarnMod(() =>
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			LayerProgress.StartAsync("Loading", UseMoongate());
		}, warn: false);
		return false;
	}

	[AsyncStateMachine(typeof(_003CUseMoongate_003Ed__5))]
	public UniTask<bool> UseMoongate()
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		_003CUseMoongate_003Ed__5 obj = default;
		obj._003C_003Et__builder = AsyncUniTaskMethodBuilder<bool>.Create();
		obj._003C_003E4__this = this;
		obj._003C_003E1__state = -1;
		obj._003C_003Et__builder.Start<_003CUseMoongate_003Ed__5>(ref obj);
		return obj._003C_003Et__builder.Task;
	}

	public void LoadMap(MapMetaData m)
	{
		if (EClass.pc.burden.GetPhase() == 4)
		{
			Msg.Say("returnOverweight");
			return;
		}
		Debug.Log((object)("loading:" + m.name + "/" + m.path));
		Debug.Log((object)m.tag);
		Zone_User zone_User = EClass.game.spatials.Find((Zone_User z) => z.idUser == m.id);
		if (zone_User == null)
		{
			zone_User = SpatialGen.Create("user", EClass.world.region, register: true) as Zone_User;
			zone_User.path = m.path;
			zone_User.idUser = m.id;
			zone_User.dateExpire = EClass.world.date.GetRaw(1);
			zone_User.name = m.name;
			if (m.underwater)
			{
				zone_User.elements.SetBase(3606, 1);
			}
		}
		Debug.Log((object)zone_User);
		MoveZone(zone_User);
	}

	public void MoveZone(Zone zone)
	{
		zone.instance = new ZoneInsstanceMoongate
		{
			uidZone = EClass._zone.uid,
			x = EClass.pc.pos.x,
			z = EClass.pc.pos.z
		};
		EClass.pc.MoveZone(zone, ZoneTransition.EnterState.Moongate);
	}

	public List<MapMetaData> ListSavedUserMap()
	{
		List<MapMetaData> list = new List<MapMetaData>();
		foreach (FileInfo item in new DirectoryInfo(CorePath.ZoneSaveUser).GetFiles().Concat(MOD.listMaps))
		{
			if (!(item.Extension != ".z"))
			{
				MapMetaData metaData = Map.GetMetaData(item.FullName);
				if (metaData != null && metaData.IsValidVersion())
				{
					metaData.path = item.FullName;
					metaData.date = item.LastWriteTime;
					list.Add(metaData);
				}
			}
		}
		return list;
	}
}
