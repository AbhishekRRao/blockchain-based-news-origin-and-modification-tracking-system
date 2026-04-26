// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract NewsTracker {

    struct Version {
        string contentHash;
        uint256 timestamp;
        address editor;
    }

    struct Article {
        uint256 id;
        address publisher;
        string title;
        uint256 createdAt;
        Version[] versions;
    }

    uint256 public articleCount;
    mapping(uint256 => Article) public articles;

    event ArticlePublished(uint256 indexed articleId, address indexed publisher, string title);
    event ArticleEdited(uint256 indexed articleId, address indexed editor, string newHash);

    function publishArticle(string memory _title, string memory _contentHash) public {
        articleCount++;

        Article storage newArticle = articles[articleCount];
        newArticle.id = articleCount;
        newArticle.publisher = msg.sender;
        newArticle.title = _title;
        newArticle.createdAt = block.timestamp;

        newArticle.versions.push(Version({
            contentHash: _contentHash,
            timestamp: block.timestamp,
            editor: msg.sender
        }));

        emit ArticlePublished(articleCount, msg.sender, _title);
    }

    function editArticle(uint256 _articleId, string memory _newContentHash) public {
        require(_articleId > 0 && _articleId <= articleCount, "Invalid article");

        Article storage article = articles[_articleId];

        article.versions.push(Version({
            contentHash: _newContentHash,
            timestamp: block.timestamp,
            editor: msg.sender
        }));

        emit ArticleEdited(_articleId, msg.sender, _newContentHash);
    }

    function getLatestVersion(uint256 _articleId) public view returns (string memory, uint256, address) {
        require(_articleId > 0 && _articleId <= articleCount, "Invalid article");

        Article storage article = articles[_articleId];
        Version storage v = article.versions[article.versions.length - 1];

        return (v.contentHash, v.timestamp, v.editor);
    }

    function getVersionCount(uint256 _articleId) public view returns (uint256) {
        require(_articleId > 0 && _articleId <= articleCount, "Invalid article");
        return articles[_articleId].versions.length;
    }

    function getVersion(uint256 _articleId, uint256 _index)
        public
        view
        returns (string memory, uint256, address)
    {
        require(_articleId > 0 && _articleId <= articleCount, "Invalid article");

        Article storage article = articles[_articleId];
        require(_index < article.versions.length, "Invalid version index");

        Version storage v = article.versions[_index];
        return (v.contentHash, v.timestamp, v.editor);
    }

    function getHistory(uint256 _articleId) public view returns (string[] memory) {
        require(_articleId > 0 && _articleId <= articleCount, "Invalid article");

        Article storage article = articles[_articleId];
        string[] memory history = new string[](article.versions.length);

        for (uint256 i = 0; i < article.versions.length; i++) {
            history[i] = article.versions[i].contentHash;
        }
        return history;
    }
}