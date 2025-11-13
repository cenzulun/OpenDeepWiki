# CLAUDE.md

本文件为 Claude Code (claude.ai/code) 提供在 OpenDeepWiki 项目中工作的详细指导。

## 项目概览

OpenDeepWiki 是一个 AI 驱动的代码知识库平台，能够将代码仓库转换为全面的文档。它使用 .NET 9.0 后端配合 Semantic Kernel 进行 AI 集成，前端使用 React 19 + TypeScript。

**核心价值：** 一分钟内将代码仓库转化为结构清晰、内容丰富的知识库。

## 技术栈

### 后端技术
- **.NET 9.0**: 现代化的 C# 框架
- **ASP.NET Core**: Web API 框架
- **Semantic Kernel**: 微软的 AI 编排框架
- **Entity Framework Core**: ORM 数据访问
- **Aspire**: 云原生应用编排

### 前端技术
- **React 19**: 最新的 React 版本
- **TypeScript**: 类型安全的 JavaScript
- **Vite**: 快速的构建工具
- **Zustand**: 轻量级状态管理
- **TailwindCSS**: 实用优先的 CSS 框架

### AI 与数据库
- **多模型支持**: OpenAI, Azure OpenAI, Anthropic Claude
- **MCP 协议**: Model Context Protocol 实现
- **多数据库**: SQLite, PostgreSQL, SQL Server, MySQL

---

## 架构详解

### 后端架构

```
src/
├── KoalaWiki/                    # 主应用程序 (ASP.NET Core Web API)
│   ├── Controllers/              # API 控制器
│   ├── Services/                 # 核心业务逻辑
│   ├── KoalaWarehouse/          # AI 文档生成管道
│   ├── plugins/                 # Semantic Kernel 插件
│   ├── Prompts/                 # AI 提示词模板
│   └── MCP/                     # MCP 服务端点
├── KoalaWiki.Core/              # 核心领域逻辑和工具类
├── KoalaWiki.Domains/           # 领域模型和实体
├── KoalaWiki.AppHost/           # Aspire 应用编排
└── Provider/                    # 数据库提供者实现
    ├── KoalaWiki.Sqlite/
    ├── KoalaWiki.Postgres/
    ├── KoalaWiki.SqlServer/
    └── KoalaWiki.MySql/
```

### 前端架构

```
web-site/
├── src/
│   ├── pages/                   # 页面组件
│   │   ├── Home/               # 首页
│   │   ├── Repository/         # 仓库详情
│   │   └── Documentation/      # 文档浏览
│   ├── components/             # 可复用组件
│   │   ├── ui/                # 基础 UI 组件
│   │   └── business/          # 业务组件
│   ├── stores/                # Zustand 状态管理
│   ├── services/              # API 客户端
│   ├── hooks/                 # 自定义 React Hooks
│   └── utils/                 # 工具函数
```

### AI 文档生成管道

```
KoalaWarehouse/
├── Analyzers/                  # 代码分析器
│   ├── StructureAnalyzer      # 项目结构分析
│   ├── DependencyAnalyzer     # 依赖关系分析
│   └── CodeComplexityAnalyzer # 代码复杂度分析
├── Generators/                # 文档生成器
│   ├── ArchitectureDocGenerator  # 架构文档
│   ├── APIDocGenerator           # API 文档
│   └── UserGuideGenerator        # 用户指南
└── Processors/               # 后处理器
    ├── MarkdownFormatter     # Markdown 格式化
    └── DiagramGenerator      # 图表生成器
```

---

## 开发命令详解

### 使用 Makefile（推荐方式）

```bash
# 构建所有 Docker 镜像
make build

# 后台启动所有服务
make up

# 开发模式（实时日志输出）
make dev

# 仅构建后端
make build-backend

# 仅构建前端
make build-frontend

# 停止所有服务
make down

# 查看实时日志
make logs

# 查看特定服务日志
make logs service=backend

# 清理所有 Docker 资源
make clean

# 重新构建并启动
make rebuild
```

### 架构特定构建

```bash
# ARM64 架构（Apple Silicon / ARM 服务器）
make build-arm

# AMD64 架构（x86_64 服务器）
make build-amd

# 多架构构建（同时构建两种架构）
make build-multi
```

### 前端开发命令

```bash
cd web-site

# 开发服务器（热重载，端口 5173）
npm run dev

# 生产环境构建
npm run build

# 代码检查和格式化
npm run lint
npm run lint:fix

# 类型检查
npm run type-check

# 预览生产构建
npm run preview

# 运行单元测试
npm run test

# 安装依赖
npm install
```

### 后端开发命令

```bash
cd src/KoalaWiki

# 恢复 NuGet 包
dotnet restore

# 构建项目
dotnet build

# 运行项目（开发模式）
dotnet run

# 运行测试
dotnet test

# 创建数据库迁移
dotnet ef migrations add MigrationName --project ../Provider/KoalaWiki.Sqlite

# 应用数据库迁移
dotnet ef database update --project ../Provider/KoalaWiki.Sqlite

# 生成迁移 SQL 脚本
dotnet ef migrations script --project ../Provider/KoalaWiki.Sqlite
```

---

## 关键配置详解

### 环境变量配置（docker-compose.yml）

#### AI 模型配置
```yaml
# 聊天模型（必须支持函数调用）
CHAT_MODEL: "gpt-4o"                    # OpenAI 模型
# CHAT_MODEL: "claude-3-5-sonnet-20241022"  # Anthropic 模型

# 分析模型（用于生成仓库目录结构）
ANALYSIS_MODEL: "gpt-4o-mini"           # 建议使用较小的模型以节省成本

# API 密钥
CHAT_API_KEY: "your-api-key-here"

# 模型提供商
MODEL_PROVIDER: "OpenAI"                # 可选: OpenAI, AzureOpenAI, Anthropic
```

#### 数据库配置
```yaml
# 数据库类型
DB_TYPE: "sqlite"                       # 可选: sqlite, postgres, sqlserver, mysql

# SQLite（默认，无需额外配置）
# 数据存储在 /app/data/koalawiki.db

# PostgreSQL 配置示例
DB_TYPE: "postgres"
ConnectionStrings__DefaultConnection: "Host=localhost;Database=koalawiki;Username=postgres;Password=your-password"

# SQL Server 配置示例
DB_TYPE: "sqlserver"
ConnectionStrings__DefaultConnection: "Server=localhost;Database=koalawiki;User Id=sa;Password=your-password"

# MySQL 配置示例
DB_TYPE: "mysql"
ConnectionStrings__DefaultConnection: "Server=localhost;Database=koalawiki;User=root;Password=your-password"
```

#### 功能开关
```yaml
# 启用增量更新（仅分析变更的文件）
ENABLE_INCREMENTAL_UPDATE: "true"

# MCP 服务可流式传输配置
MCP_STREAMABLE: "true"

# 日志级别
Logging__LogLevel__Default: "Information"

# CORS 配置
CORS_ORIGINS: "http://localhost:5173,http://localhost:3000"
```

### 完整配置示例

**开发环境配置：**
```yaml
environment:
  - CHAT_MODEL=gpt-4o-mini
  - ANALYSIS_MODEL=gpt-4o-mini
  - CHAT_API_KEY=sk-xxx
  - MODEL_PROVIDER=OpenAI
  - DB_TYPE=sqlite
  - ENABLE_INCREMENTAL_UPDATE=true
  - MCP_STREAMABLE=true
  - ASPNETCORE_ENVIRONMENT=Development
  - Logging__LogLevel__Default=Debug
```

**生产环境配置：**
```yaml
environment:
  - CHAT_MODEL=gpt-4o
  - ANALYSIS_MODEL=gpt-4o-mini
  - CHAT_API_KEY=${OPENAI_API_KEY}
  - MODEL_PROVIDER=OpenAI
  - DB_TYPE=postgres
  - ENABLE_INCREMENTAL_UPDATE=true
  - MCP_STREAMABLE=true
  - ASPNETCORE_ENVIRONMENT=Production
  - Logging__LogLevel__Default=Warning
  - ConnectionStrings__DefaultConnection=${DATABASE_URL}
```

---

## 开发工作流与最佳实践

### 后端开发工作流

#### 1. 添加新的 API 端点

**场景：** 添加一个获取仓库统计信息的 API。

```csharp
// src/KoalaWiki/Controllers/RepositoryController.cs
[ApiController]
[Route("api/[controller]")]
public class RepositoryController : ControllerBase
{
    private readonly IRepositoryService _repositoryService;
    
    public RepositoryController(IRepositoryService repositoryService)
    {
        _repositoryService = repositoryService;
    }
    
    /// <summary>
    /// 获取仓库统计信息
    /// </summary>
    /// <param name="owner">仓库所有者</param>
    /// <param name="name">仓库名称</param>
    [HttpGet("{owner}/{name}/statistics")]
    public async Task<ActionResult<RepositoryStatistics>> GetStatistics(
        string owner, 
        string name)
    {
        try
        {
            var stats = await _repositoryService.GetStatisticsAsync(owner, name);
            return Ok(stats);
        }
        catch (NotFoundException ex)
        {
            return NotFound(new { message = ex.Message });
        }
    }
}
```

**对应的服务实现：**
```csharp
// src/KoalaWiki/Services/RepositoryService.cs
public class RepositoryService : IRepositoryService
{
    private readonly IRepository<Repository> _repository;
    
    public async Task<RepositoryStatistics> GetStatisticsAsync(
        string owner, 
        string name)
    {
        var repo = await _repository.FirstOrDefaultAsync(
            r => r.Owner == owner && r.Name == name
        ) ?? throw new NotFoundException($"Repository {owner}/{name} not found");
        
        return new RepositoryStatistics
        {
            TotalFiles = repo.Files.Count,
            TotalLines = repo.Files.Sum(f => f.LineCount),
            DocumentCount = repo.Documents.Count,
            LastUpdated = repo.UpdatedAt
        };
    }
}
```

#### 2. 添加新的数据库实体

**场景：** 添加代码审查功能的实体。

```csharp
// KoalaWiki.Domains/Entities/CodeReview.cs
public class CodeReview : BaseEntity
{
    public string RepositoryId { get; set; }
    public Repository Repository { get; set; }
    
    public string FilePath { get; set; }
    public string ReviewContent { get; set; }
    public ReviewStatus Status { get; set; }
    public DateTime ReviewedAt { get; set; }
    
    // 导航属性
    public ICollection<ReviewComment> Comments { get; set; }
}

public enum ReviewStatus
{
    Pending,
    Approved,
    ChangesRequested
}
```

**创建迁移：**
```bash
# 添加迁移
dotnet ef migrations add AddCodeReview --project ../Provider/KoalaWiki.Sqlite

# 查看生成的 SQL
dotnet ef migrations script --project ../Provider/KoalaWiki.Sqlite

# 应用迁移
dotnet ef database update --project ../Provider/KoalaWiki.Sqlite
```

#### 3. 扩展 Semantic Kernel 插件

**场景：** 添加代码质量分析插件。

```csharp
// src/KoalaWiki/plugins/CodeQualityPlugin.cs
using Microsoft.SemanticKernel;
using System.ComponentModel;

public class CodeQualityPlugin
{
    [KernelFunction]
    [Description("分析代码质量并提供改进建议")]
    public async Task<string> AnalyzeCodeQuality(
        [Description("要分析的代码内容")] string code,
        [Description("编程语言")] string language)
    {
        // 实现代码质量分析逻辑
        var metrics = new
        {
            Complexity = CalculateComplexity(code),
            Maintainability = CalculateMaintainability(code),
            TestCoverage = EstimateTestCoverage(code)
        };
        
        return $@"代码质量分析结果:
- 复杂度: {metrics.Complexity}/10
- 可维护性: {metrics.Maintainability}/10
- 测试覆盖率: {metrics.TestCoverage}%

建议: {GenerateSuggestions(metrics)}";
    }
    
    private int CalculateComplexity(string code)
    {
        // 计算圈复杂度
        int complexity = 1;
        var keywords = new[] { "if", "else", "while", "for", "switch", "case" };
        foreach (var keyword in keywords)
        {
            complexity += System.Text.RegularExpressions.Regex
                .Matches(code, $@"\b{keyword}\b").Count;
        }
        return Math.Min(complexity, 10);
    }
}
```

**注册插件：**
```csharp
// src/KoalaWiki/Program.cs
builder.Services.AddKernel()
    .Plugins.AddFromType<CodeQualityPlugin>();
```

### 前端开发工作流

#### 1. 创建新页面

**场景：** 添加代码审查页面。

```typescript
// web-site/src/pages/CodeReview/CodeReviewPage.tsx
import { useState, useEffect } from 'react';
import { useParams } from 'react-router-dom';
import { reviewService } from '@/services/reviewService';
import { CodeEditor } from '@/components/CodeEditor';
import { ReviewComments } from '@/components/ReviewComments';

export const CodeReviewPage = () => {
  const { owner, repo, filePath } = useParams();
  const [code, setCode] = useState('');
  const [review, setReview] = useState(null);
  const [loading, setLoading] = useState(true);
  
  useEffect(() => {
    const loadReview = async () => {
      try {
        const data = await reviewService.getReview(owner, repo, filePath);
        setCode(data.code);
        setReview(data.review);
      } catch (error) {
        console.error('Failed to load review:', error);
      } finally {
        setLoading(false);
      }
    };
    
    loadReview();
  }, [owner, repo, filePath]);
  
  if (loading) {
    return <LoadingSpinner />;
  }
  
  return (
    <div className="grid grid-cols-2 gap-4 h-screen">
      <CodeEditor 
        value={code}
        language="typescript"
        readOnly
      />
      <ReviewComments 
        review={review}
        onSubmit={handleSubmitComment}
      />
    </div>
  );
};
```

#### 2. 创建可复用组件

**场景：** 创建一个带加载状态的按钮组件。

```typescript
// web-site/src/components/ui/LoadingButton.tsx
import { ButtonHTMLAttributes, ReactNode } from 'react';
import { Loader2 } from 'lucide-react';

interface LoadingButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  loading?: boolean;
  children: ReactNode;
  variant?: 'primary' | 'secondary' | 'danger';
}

export const LoadingButton = ({
  loading = false,
  children,
  variant = 'primary',
  disabled,
  className = '',
  ...props
}: LoadingButtonProps) => {
  const baseClasses = 'px-4 py-2 rounded-md font-medium transition-colors';
  const variantClasses = {
    primary: 'bg-blue-600 hover:bg-blue-700 text-white',
    secondary: 'bg-gray-200 hover:bg-gray-300 text-gray-900',
    danger: 'bg-red-600 hover:bg-red-700 text-white'
  };
  
  return (
    <button
      className={`${baseClasses} ${variantClasses[variant]} ${className} 
        ${(loading || disabled) ? 'opacity-50 cursor-not-allowed' : ''}`}
      disabled={loading || disabled}
      {...props}
    >
      {loading && <Loader2 className="inline w-4 h-4 mr-2 animate-spin" />}
      {children}
    </button>
  );
};
```

**使用示例：**
```typescript
import { LoadingButton } from '@/components/ui/LoadingButton';

function MyComponent() {
  const [isSubmitting, setIsSubmitting] = useState(false);
  
  const handleSubmit = async () => {
    setIsSubmitting(true);
    try {
      await api.submitData();
    } finally {
      setIsSubmitting(false);
    }
  };
  
  return (
    <LoadingButton 
      loading={isSubmitting}
      onClick={handleSubmit}
      variant="primary"
    >
      提交审查
    </LoadingButton>
  );
}
```

#### 3. 状态管理（Zustand）

**场景：** 创建仓库状态管理。

```typescript
// web-site/src/stores/repositoryStore.ts
import { create } from 'zustand';
import { persist } from 'zustand/middleware';

interface Repository {
  id: string;
  owner: string;
  name: string;
  description: string;
  lastAnalyzed: Date;
}

interface RepositoryStore {
  repositories: Repository[];
  currentRepository: Repository | null;
  
  // Actions
  setRepositories: (repos: Repository[]) => void;
  setCurrentRepository: (repo: Repository | null) => void;
  addRepository: (repo: Repository) => void;
  removeRepository: (id: string) => void;
  updateRepository: (id: string, updates: Partial<Repository>) => void;
}

export const useRepositoryStore = create<RepositoryStore>()(
  persist(
    (set) => ({
      repositories: [],
      currentRepository: null,
      
      setRepositories: (repos) => set({ repositories: repos }),
      
      setCurrentRepository: (repo) => set({ currentRepository: repo }),
      
      addRepository: (repo) => 
        set((state) => ({ 
          repositories: [...state.repositories, repo] 
        })),
      
      removeRepository: (id) =>
        set((state) => ({
          repositories: state.repositories.filter(r => r.id !== id),
          currentRepository: state.currentRepository?.id === id 
            ? null 
            : state.currentRepository
        })),
      
      updateRepository: (id, updates) =>
        set((state) => ({
          repositories: state.repositories.map(r =>
            r.id === id ? { ...r, ...updates } : r
          )
        }))
    }),
    {
      name: 'repository-storage'
    }
  )
);
```

**使用示例：**
```typescript
import { useRepositoryStore } from '@/stores/repositoryStore';

function RepositoryList() {
  const { repositories, removeRepository } = useRepositoryStore();
  
  return (
    <ul>
      {repositories.map(repo => (
        <li key={repo.id}>
          {repo.name}
          <button onClick={() => removeRepository(repo.id)}>
            删除
          </button>
        </li>
      ))}
    </ul>
  );
}
```

#### 4. API 服务封装

**场景：** 封装仓库相关的 API 调用。

```typescript
// web-site/src/services/repositoryService.ts
import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000';

const apiClient = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json'
  }
});

// 请求拦截器
apiClient.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('auth_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// 响应拦截器
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // 处理未授权
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

export const repositoryService = {
  // 获取所有仓库
  async getAll() {
    const { data } = await apiClient.get('/api/repositories');
    return data;
  },
  
  // 获取单个仓库
  async getById(owner: string, name: string) {
    const { data } = await apiClient.get(`/api/repositories/${owner}/${name}`);
    return data;
  },
  
  // 分析仓库
  async analyze(owner: string, name: string, branch = 'main') {
    const { data } = await apiClient.post(
      `/api/repositories/${owner}/${name}/analyze`,
      { branch }
    );
    return data;
  },
  
  // 获取文档
  async getDocumentation(owner: string, name: string) {
    const { data } = await apiClient.get(
      `/api/repositories/${owner}/${name}/documentation`
    );
    return data;
  },
  
  // 删除仓库
  async delete(owner: string, name: string) {
    await apiClient.delete(`/api/repositories/${owner}/${name}`);
  }
};
```

---

## AI 集成开发指南

### 1. 自定义提示词模板

**场景：** 创建架构文档生成提示词。

```csharp
// src/KoalaWiki/Prompts/ArchitectureDocPrompt.cs
public class ArchitectureDocPrompt
{
    public static string Template = @"
你是一位资深软件架构师。请根据以下代码仓库信息，生成一份详细的架构文档。

## 仓库信息
- 名称: {{$repositoryName}}
- 语言: {{$primaryLanguage}}
- 文件数: {{$fileCount}}

## 目录结构
{{$directoryStructure}}

## 主要依赖
{{$dependencies}}

请生成包含以下内容的架构文档：
1. 系统概述
2. 技术栈分析
3. 模块划分
4. 数据流图
5. 关键设计决策
6. 潜在改进建议

要求：
- 使用 Markdown 格式
- 包含 Mermaid 图表
- 专业且易于理解
- 突出关键架构模式
";
}
```

**使用提示词：**
```csharp
// src/KoalaWiki/Services/DocumentGenerationService.cs
public class DocumentGenerationService
{
    private readonly Kernel _kernel;
    
    public async Task<string> GenerateArchitectureDocAsync(Repository repo)
    {
        var arguments = new KernelArguments
        {
            ["repositoryName"] = $"{repo.Owner}/{repo.Name}",
            ["primaryLanguage"] = repo.PrimaryLanguage,
            ["fileCount"] = repo.FileCount.ToString(),
            ["directoryStructure"] = GetDirectoryStructure(repo),
            ["dependencies"] = GetDependencies(repo)
        };
        
        var result = await _kernel.InvokePromptAsync(
            ArchitectureDocPrompt.Template,
            arguments
        );
        
        return result.ToString();
    }
}
```

### 2. 函数调用（Function Calling）

**场景：** 实现智能代码搜索。

```csharp
// src/KoalaWiki/plugins/CodeSearchPlugin.cs
public class CodeSearchPlugin
{
    private readonly ICodeIndexService _indexService;
    
    [KernelFunction]
    [Description("在代码库中搜索特定功能或模式")]
    public async Task<string> SearchCode(
        [Description("搜索关键词或自然语言描述")] string query,
        [Description("仓库所有者")] string owner,
        [Description("仓库名称")] string name,
        [Description("文件类型过滤，如 .cs, .ts")] string? fileExtension = null)
    {
        var results = await _indexService.SearchAsync(
            owner, 
            name, 
            query, 
            fileExtension
        );
        
        if (!results.Any())
        {
            return "未找到相关代码片段。";
        }
        
        var response = new StringBuilder();
        response.AppendLine($"找到 {results.Count} 个相关结果：\n");
        
        foreach (var result in results.Take(5))
        {
            response.AppendLine($"📄 {result.FilePath}");
            response.AppendLine($"```{result.Language}");
            response.AppendLine(result.CodeSnippet);
            response.AppendLine("```\n");
        }
        
        return response.ToString();
    }
    
    [KernelFunction]
    [Description("解释代码片段的功能")]
    public async Task<string> ExplainCode(
        [Description("要解释的代码")] string code,
        [Description("编程语言")] string language)
    {
        // 使用 LLM 解释代码
        var prompt = $@"请解释以下 {language} 代码的功能：

```{language}
{code}
```

请提供：
1. 代码的主要功能
2. 关键算法或逻辑
3. 可能的使用场景
4. 潜在的优化建议";
        
        var result = await _kernel.InvokePromptAsync(prompt);
        return result.ToString();
    }
   }
```

**在聊天中使用：**
```csharp
public class ChatService
{
    private readonly Kernel _kernel;
    
    public async Task<string> ChatAsync(string userMessage, string owner, string repo)
    {
        // 配置自动函数调用
        var settings = new OpenAIPromptExecutionSettings
        {
            ToolCallBehavior = ToolCallBehavior.AutoInvokeKernelFunctions
        };
        
        var chatHistory = new ChatHistory();
        chatHistory.AddSystemMessage($"你是 {owner}/{repo} 仓库的 AI 助手。");
        chatHistory.AddUserMessage(userMessage);
        
        var result = await _kernel.GetRequiredService<IChatCompletionService>()
            .GetChatMessageContentAsync(chatHistory, settings);
        
        return result.Content;
    }
}
```

### 3. MCP 服务器实现

**场景：** 将 OpenDeepWiki 作为 MCP 服务器供其他 AI 使用。

```csharp
// src/KoalaWiki/MCP/MCPServer.cs
[ApiController]
[Route("api/mcp")]
public class MCPController : ControllerBase
{
    private readonly IRepositoryService _repositoryService;
    private readonly IDocumentService _documentService;
    
    /// <summary>
    /// MCP 工具列表
    /// </summary>
    [HttpGet("tools")]
    public IActionResult GetTools()
    {
        return Ok(new
        {
            tools = new[]
            {
                new
                {
                    name = "get_repository_structure",
                    description = "获取仓库的目录结构",
                    inputSchema = new
                    {
                        type = "object",
                        properties = new
                        {
                            owner = new { type = "string" },
                            name = new { type = "string" }
                        },
                        required = new[] { "owner", "name" }
                    }
                },
                new
                {
                    name = "search_code",
                    description = "在仓库中搜索代码",
                    inputSchema = new
                    {
                        type = "object",
                        properties = new
                        {
                            owner = new { type = "string" },
                            name = new { type = "string" },
                            query = new { type = "string" }
                        },
                        required = new[] { "owner", "name", "query" }
                    }
                }
            }
        });
    }