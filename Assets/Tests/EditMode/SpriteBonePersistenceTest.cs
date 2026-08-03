using System.IO;
using System.Linq;
using NUnit.Framework;
using UnityEditor;
using UnityEditor.U2D.Sprites;
using UnityEngine;
using UnityEngine.U2D;

/// <summary>
/// D-1 선행 검증 (docs/DECISIONS.md).
///
/// 질문: 스크립트로 쓴 SpriteBone이 **재임포트 후에도 살아남는가?**
///
/// 이게 안 되면 spine-ai → Unity 2D Animation 경로 전체가 무너진다.
/// (spine-ai는 Python이라 Unity 에셋을 직접 못 쓰고, Editor C# API를 거쳐야 한다.
///  커뮤니티에 "에디터 스크립트 수정이 영속화되지 않는다"는 보고가 있어 실증이 필요했다.)
///
/// 이 테스트가 실패하면 Spine 경로로 되돌아가는 근거가 된다. 지우지 말 것.
/// </summary>
public class SpriteBonePersistenceTest
{
    const string Dir = "Assets/Tests/EditMode/_fixtures";
    const string Path = Dir + "/bone_persistence_probe.png";

    [SetUp]
    public void CreateProbeSprite()
    {
        Directory.CreateDirectory(Dir);

        // 32x32 단색 텍스처. 아트가 아니라 "본을 붙일 대상"이 필요할 뿐이다.
        var tex = new Texture2D(32, 32);
        var px = Enumerable.Repeat(Color.white, 32 * 32).ToArray();
        tex.SetPixels(px);
        tex.Apply();
        File.WriteAllBytes(Path, tex.EncodeToPNG());
        Object.DestroyImmediate(tex);

        AssetDatabase.ImportAsset(Path, ImportAssetOptions.ForceSynchronousImport);

        var importer = (TextureImporter)AssetImporter.GetAtPath(Path);
        importer.textureType = TextureImporterType.Sprite;
        importer.spriteImportMode = SpriteImportMode.Single;
        importer.SaveAndReimport();
    }

    [TearDown]
    public void Cleanup()
    {
        AssetDatabase.DeleteAsset(Path);
        AssetDatabase.DeleteAsset(Dir);
    }

    [Test]
    public void SpriteBones_SurviveReimport()
    {
        // ── 1. 본 2개짜리 체인을 스크립트로 기록 ──
        var written = new[]
        {
            new SpriteBone
            {
                name = "root", parentId = -1, length = 10f,
                position = new Vector3(0f, 0f, 0f), rotation = Quaternion.identity,
            },
            new SpriteBone
            {
                name = "child", parentId = 0, length = 7f,
                position = new Vector3(10f, 0f, 0f),
                rotation = Quaternion.Euler(0f, 0f, 30f),
            },
        };

        WriteBones(written);

        // ── 2. 강제 재임포트 — 여기서 날아가는지가 핵심 ──
        AssetDatabase.ImportAsset(Path, ImportAssetOptions.ForceUpdate | ImportAssetOptions.ForceSynchronousImport);

        // ── 3. 다시 읽어서 대조 ──
        var read = ReadBones();

        Assert.IsNotNull(read, "재임포트 후 본 목록을 읽지 못했다.");
        Assert.AreEqual(written.Length, read.Count,
            $"본 개수가 다르다. 쓴 것 {written.Length}, 읽은 것 {read.Count} — 재임포트가 본을 날렸다.");

        for (int i = 0; i < written.Length; i++)
        {
            Assert.AreEqual(written[i].name, read[i].name, $"[{i}] 이름 불일치");
            Assert.AreEqual(written[i].parentId, read[i].parentId, $"[{i}] 부모 인덱스 불일치 — 계층이 깨졌다");
            Assert.AreEqual(written[i].length, read[i].length, 0.001f, $"[{i}] length 불일치");
            Assert.AreEqual(written[i].position.x, read[i].position.x, 0.001f, $"[{i}] position.x 불일치");
            Assert.AreEqual(written[i].position.y, read[i].position.y, 0.001f, $"[{i}] position.y 불일치");
            Assert.AreEqual(written[i].rotation.eulerAngles.z, read[i].rotation.eulerAngles.z, 0.1f,
                $"[{i}] rotation 불일치");
        }
    }

    // ── 헬퍼: spine-ai 어댑터가 쓸 실제 경로와 동일한 API를 탄다 ──

    static ISpriteEditorDataProvider GetProvider()
    {
        var factories = new SpriteDataProviderFactories();
        factories.Init();
        var importer = AssetImporter.GetAtPath(Path);
        var provider = factories.GetSpriteEditorDataProviderFromObject(importer);
        Assert.IsNotNull(provider, "SpriteEditorDataProvider를 얻지 못했다 (2D Sprite 패키지 확인).");
        provider.InitSpriteEditorDataProvider();
        return provider;
    }

    static GUID SpriteGuid(ISpriteEditorDataProvider provider)
    {
        var rects = provider.GetSpriteRects();
        Assert.IsNotEmpty(rects, "SpriteRect가 없다 — Sprite 임포트 설정 실패.");
        return rects[0].spriteID;
    }

    static void WriteBones(SpriteBone[] bones)
    {
        var provider = GetProvider();
        var boneProvider = provider.GetDataProvider<ISpriteBoneDataProvider>();
        Assert.IsNotNull(boneProvider, "ISpriteBoneDataProvider 미제공 — 2D Animation 패키지 확인.");

        boneProvider.SetBones(SpriteGuid(provider), bones.ToList());
        provider.Apply();

        // Apply()만으로는 디스크에 안 내려간다. 임포터를 저장해야 .meta에 박힌다.
        var importer = AssetImporter.GetAtPath(Path);
        EditorUtility.SetDirty(importer);
        importer.SaveAndReimport();
    }

    static System.Collections.Generic.List<SpriteBone> ReadBones()
    {
        var provider = GetProvider();
        var boneProvider = provider.GetDataProvider<ISpriteBoneDataProvider>();
        return boneProvider?.GetBones(SpriteGuid(provider));
    }
}
